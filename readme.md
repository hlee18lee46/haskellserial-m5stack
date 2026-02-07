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


##Data format

"{"device_id":"m5-enviii-01","temp_c":21.94,"hum_pct":33.2,"ms":730212}

Guarantees

device_id present and sane

temp_c numeric and in range

hum_pct numeric and 0..100