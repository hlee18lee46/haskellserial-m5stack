-- src/IOT/Boundary/Types.hs
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}

module IOT.Boundary.Types
  ( DeviceId(..)
  , Celsius(..)
  , Percent(..)
  , Millis(..)
  , Reading(..)
  , DecodeError(..)
  , prettyDecodeError
  ) where

import Data.Text (Text)
import qualified Data.Text as T
import GHC.Generics (Generic)

newtype DeviceId = DeviceId { unDeviceId :: Text }
  deriving (Eq, Show, Generic)

newtype Celsius = Celsius { unCelsius :: Double }
  deriving (Eq, Show, Generic)

newtype Percent = Percent { unPercent :: Double }
  deriving (Eq, Show, Generic)

newtype Millis = Millis { unMillis :: Int }
  deriving (Eq, Show, Generic)

data Reading = Reading
  { rDeviceId :: DeviceId
  , rTempC    :: Celsius
  , rHumPct   :: Percent
  , rMs       :: Maybe Millis
  } deriving (Eq, Show, Generic)

data DecodeError
  = BadJson Text
  | MissingField Text
  | TypeMismatch Text Text Text
  | OutOfRange Text Double Double Double
  deriving (Eq, Show)

prettyDecodeError :: DecodeError -> Text
prettyDecodeError e =
  case e of
    BadJson msg ->
      "BadJson: " <> msg
    MissingField path ->
      "MissingField: " <> path
    TypeMismatch path expT actT ->
      "TypeMismatch: " <> path <> " expected " <> expT <> ", got " <> actT
    OutOfRange path v lo hi ->
      "OutOfRange: " <> path <> " = " <> tshow v
        <> " (expected " <> tshow lo <> ".." <> tshow hi <> ")"
  where
    tshow :: Show a => a -> Text
    tshow = T.pack . show
