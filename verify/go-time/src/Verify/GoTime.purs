module Verify.GoTime where

import Prelude

import Data.Either (Either(..))
import Effect (Effect)
import Effect.Console (log)
import Go.Time (LocationName(..))
import Go.Time as Time

main :: Effect Unit
main = do
  case Time.parse Time.rfc3339 "2026-11-25T10:30:00Z" of
    Left failure -> log ("parse failed: " <> show failure)
    Right instant -> do
      log ("date only: " <> Time.format Time.dateOnly instant)
      log ("time only: " <> Time.format Time.timeOnly instant)
  berlin <- Time.loadLocation (LocationName "Europe/Berlin")
  case berlin of
    Left failure -> log ("no Europe/Berlin: " <> show failure)
    Right location -> case Time.parseInLocation Time.dateTime location "2026-03-29 01:30:00" of
      Left failure -> log ("parse in Berlin failed: " <> show failure)
      Right beforeTheSwitch -> do
        log ("in Berlin: " <> Time.format Time.rfc3339 beforeTheSwitch)
        log ("an hour later: " <> Time.format Time.rfc3339 (Time.add (Time.hours 1) beforeTheSwitch))
  case Time.parseDuration "1h30m15s" of
    Left failure -> log ("parseDuration failed: " <> show failure)
    Right duration -> do
      log ("duration: " <> Time.showDuration duration)
      log ("plus 45m: " <> Time.showDuration (duration <> Time.minutes 45))
