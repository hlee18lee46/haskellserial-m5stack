# Demo
https://youtu.be/fXAkPRBvdGk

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




##iot-boundary

A typed boundary for IoT sensor streams

Problem

IoT systems ingest data from the physical world, but the data they receive is often untrusted:

Sensors glitch or return invalid values

Serial communication can corrupt messages

Firmware bugs emit malformed JSON

Boundary checks are scattered or forgotten

In typical pipelines (e.g. Python + pyserial), validation is optional and manual. If one check is missing, invalid data silently enters databases, analytics, or alerting systems.

Key Insight

The most important place to validate data is at the boundary — the moment raw bytes enter the system.

Once invalid data passes the boundary, every downstream component must defensively re-check it, wasting resources and increasing risk.

What This Project Does

iot-boundary is a Haskell library that enforces correctness at the boundary between raw IoT data and application logic.

It reads newline-delimited JSON sensor messages and converts them into strongly-typed domain values:

DeviceId

Celsius

Percent

Millis

If a value is invalid (e.g. humidity = 150%), the data is rejected immediately and never reaches downstream code.

Architecture
Traditional Python Pipeline
Sensor
→ M5Stack firmware (C++)
→ USB serial
→ pyserial (raw strings)
→ manual runtime checks (optional)
→ printing / MongoDB / alerts


Validation is manual

Easy to forget checks

Invalid states are representable

Errors discovered late

iot-boundary Pipeline
Sensor
→ M5Stack firmware (C++)
→ USB serial
→ iot-boundary (typed boundary)
→ validated domain values
→ printing / databases / alerts


Validation is mandatory

Invalid data cannot be represented

Downstream code assumes correctness

Errors discovered immediately

##Why Haskell?

Python can validate data — but Haskell makes it hard to do it wrong.

Python

Boundary checks are runtime-only

Validation logic is scattered

Easy to bypass accidentally

Invalid values still have a type (float)

Haskell

Boundary enforced by the type system

Validation is centralized

Invalid states are unrepresentable

Downstream code cannot compile if it assumes invalid data

Haskell doesn’t just validate data — it encodes correctness into the program itself.

Example
Input (from sensor)
{"device_id":"m5-enviii-01","temp_c":21.94,"hum_pct":150,"ms":730212}

Python (if a check is missing)
[ACCEPTED] hum_pct=150.0

Haskell (iot-boundary)
[REJECTED] OutOfRange: .hum_pct = 150.0 (expected 0.0..100.0)


The invalid value never enters the system.

Why This Matters
Safety

Prevents corrupted or malicious data from propagating

Reduces silent data poisoning

Performance

Early rejection avoids wasted database writes

Downstream systems do less defensive checking

Maintainability

Boundary logic lives in one place

Adding new sensors or fields is safer

Developer Experience

Fewer runtime surprises

Bugs surface during development, not production

Who Is This For?

IoT developers ingesting sensor streams

Data engineers building ingestion pipelines

Teams tired of chasing bad data downstream

Haskell users looking for a real-world boundary problem