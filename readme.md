# iot-boundary

Typed boundary for IoT sensor readings (NDJSON over serial).

## Install
Add to your .cabal:
build-depends: iot-boundary

## Use
```haskell
import IOT.Boundary.Decode (decodeReading)

case decodeReading lineBytes of
  Left err -> ...
  Right reading -> ...
