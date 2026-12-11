module Verify.YogaStromIO where

import Prelude

import Data.Either (Either(..))
import Effect (Effect)
import Go.IO (launchIO_)
import Go.IO.Console (log)
import Mog (Mog, runMog)
import Yoga.Mog.Strom as Strom

main :: Effect Unit
main = launchIO_ do
  collected <- runMog unit firstThreeEvenNumbers
  case collected of
    Left _ -> log "the stream failed"
    Right numbers -> log ("first three even numbers: " <> show numbers)
  summed <- runMog unit oneToAHundredSummed
  case summed of
    Left _ -> log "the fold failed"
    Right total -> log ("1 to 100 summed: " <> show total)

firstThreeEvenNumbers :: Mog Unit () (Array Int)
firstThreeEvenNumbers = Strom.range 1 1000000 # map (_ * 2) # Strom.take 3 # Strom.runCollect

oneToAHundredSummed :: Mog Unit () Int
oneToAHundredSummed = Strom.range 1 101 # Strom.runFold 0 (+)
