-- | Mog on Go: a capability read from the context, and an error thrown as a one-field record and
-- | handled by a record of handlers.
module Verify.Mog where

import Prelude

import Data.Either (Either(..))
import Effect (Effect)
import Effect.Console (log)
import Go.IO (launchIO_)
import Mog (ask, handleErrors, liftEffect, runMog, throw)

main :: Effect Unit
main = launchIO_ do
  greeting <- runMog { greeting: "moin" } (ask <#> _.greeting)
  log ("ask: " <> outcome greeting) # liftEffect
  handled <- runMog {} (throw { missing: 42 } # handleErrors { missing: \id -> pure ("no user " <> show id) })
  log ("handleErrors: " <> outcome handled) # liftEffect

outcome :: forall failure. Either failure String -> String
outcome = case _ of
  Left _ -> "failed"
  Right value -> value
