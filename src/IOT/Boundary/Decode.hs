-- src/IOT/Boundary/Decode.hs
{-# LANGUAGE OverloadedStrings #-}

module IOT.Boundary.Decode
  ( decodeReading
  ) where

import Data.Aeson (Value(..), eitherDecodeStrict')
import Data.Aeson.Key (fromText)
import qualified Data.Aeson.KeyMap as KM
import Data.ByteString (ByteString)
import Data.Scientific (Scientific, toRealFloat)
import Data.Text (Text)
import qualified Data.Text as T

import IOT.Boundary.Types

-- | Decode + validate one NDJSON line produced by your M5Stack:
--   {"device_id":"m5-enviii-01","temp_c":21.94,"hum_pct":33.2,"ms":730212}
decodeReading :: ByteString -> Either DecodeError Reading
decodeReading bs =
  case eitherDecodeStrict' bs of
    Left err -> Left (BadJson (T.pack err))
    Right v  -> decodeValue v

decodeValue :: Value -> Either DecodeError Reading
decodeValue (Object obj) = do
  devTxt <- reqText obj "device_id"
  tmpSci <- reqNumber obj "temp_c"
  humSci <- reqNumber obj "hum_pct"
  msInt  <- optInt obj "ms"

  dev <- validateDeviceId devTxt

  let tmp = toRealFloat tmpSci :: Double
      hum = toRealFloat humSci :: Double

  tmp' <- inRange ".temp_c" tmp (-40) 125
  hum' <- inRange ".hum_pct" hum 0 100

  pure Reading
    { rDeviceId = dev
    , rTempC    = Celsius tmp'
    , rHumPct   = Percent hum'
    , rMs       = Millis <$> msInt
    }

decodeValue _ =
  Left (TypeMismatch "." "object" "non-object")

-- ---------- helpers ----------

reqText :: KM.KeyMap Value -> Text -> Either DecodeError Text
reqText obj k =
  case KM.lookup (fromText k) obj of
    Nothing         -> Left (MissingField ("." <> k))
    Just (String s) -> Right s
    Just v          -> Left (TypeMismatch ("." <> k) "string" (valueType v))

reqNumber :: KM.KeyMap Value -> Text -> Either DecodeError Scientific
reqNumber obj k =
  case KM.lookup (fromText k) obj of
    Nothing         -> Left (MissingField ("." <> k))
    Just (Number n) -> Right n
    Just v          -> Left (TypeMismatch ("." <> k) "number" (valueType v))

optInt :: KM.KeyMap Value -> Text -> Either DecodeError (Maybe Int)
optInt obj k =
  case KM.lookup (fromText k) obj of
    Nothing         -> Right Nothing
    Just Null       -> Right Nothing
    Just (Number n) -> Right (Just (round (toRealFloat n :: Double)))
    Just v          -> Left (TypeMismatch ("." <> k) "integer" (valueType v))

validateDeviceId :: Text -> Either DecodeError DeviceId
validateDeviceId t
  | T.null t =
      Left (MissingField ".device_id")
  | T.length t > 64 =
      Left (OutOfRange ".device_id.length"
            (fromIntegral (T.length t)) 1 64)
  | not (T.all validChar t) =
      Left (TypeMismatch ".device_id"
            "alphanumeric / - / _" "invalid chars")
  | otherwise =
      Right (DeviceId t)
  where
    validChar c =
      c == '-' || c == '_' ||
      ('0' <= c && c <= '9') ||
      ('a' <= c && c <= 'z') ||
      ('A' <= c && c <= 'Z')

inRange :: Text -> Double -> Double -> Double -> Either DecodeError Double
inRange path v lo hi
  | v < lo || v > hi = Left (OutOfRange path v lo hi)
  | otherwise        = Right v

valueType :: Value -> Text
valueType v =
  case v of
    Object _ -> "object"
    Array _  -> "array"
    String _ -> "string"
    Number _ -> "number"
    Bool _   -> "bool"
    Null     -> "null"
