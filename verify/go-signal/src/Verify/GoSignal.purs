module Verify.GoSignal where

import Prelude

import Data.Time.Duration (Milliseconds(..))
import Effect (Effect)
import Effect.Aff (delay, forkAff, joinFiber, launchAff_)
import Effect.Class (liftEffect)
import Effect.Class.Console (log, logShow)
import Go.IO.Context (background)
import Go.IO.Context.Aff (untilDone, withTimeoutAff)
import Go.OS.Signal (Signal(..), awaitSignalAff, raise, stopGracefullyAff)

main :: Effect Unit
main = launchAff_ do
  waiting <- forkAff (awaitSignalAff [ User2, User1 ])
  raise User1 # liftEffect
  joinFiber waiting >>= \signal -> log ("got " <> show signal)
  stopGracefullyAff (Milliseconds 50.0) (delay (Milliseconds 5000.0)) Terminate >>= logShow
  withTimeoutAff (Milliseconds 50.0) background (\context -> untilDone context (delay (Milliseconds 5000.0) $> "finished")) >>= logShow
