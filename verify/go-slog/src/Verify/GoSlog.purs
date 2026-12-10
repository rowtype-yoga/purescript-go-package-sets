module Verify.GoSlog where

import Prelude

import Data.Time.Duration (Milliseconds(..))
import Effect (Effect)
import Go.Log.Slog (Format(..), Level(..), Output(..), defaultOptions)
import Go.Log.Slog as Log

main :: Effect Unit
main = do
  text <- Log.newLogger (defaultOptions { output = Stdout, timestamps = false })
  Log.info text "listening" { address: ":8080", tls: false }
  Log.debug text "not written" {}
  Log.warn (Log.withGroup "request" text) "slow" { path: "/report", took: Milliseconds 1250.0 }
  json <- Log.newLogger { format: JSON, level: Debug, output: Stdout, timestamps: false }
  Log.debug (Log.with { service: "api" } json) "cache" { hits: 41, keys: [ "a", "b" ], user: { id: 7, name: "Ada" } }
