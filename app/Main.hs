{-# LANGUAGE OverloadedStrings #-}

module Main where

import qualified Data.ByteString.Char8 as B
import qualified Data.Text as T
import qualified Data.Text.IO as TIO
import System.IO (isEOF)

import IOT.Boundary.Decode (decodeReading)
import IOT.Boundary.Types (prettyDecodeError)

main :: IO ()
main = loop
  where
    loop :: IO ()
    loop = do
      eof <- isEOF
      if eof
        then pure ()
        else do
          line <- B.getLine
          case decodeReading line of
            Left err ->
              TIO.putStrLn ("[REJECTED] " <> prettyDecodeError err)
            Right r  ->
              TIO.putStrLn ("[OK] " <> T.pack (show r))
          loop
