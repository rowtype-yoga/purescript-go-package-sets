-- | Mog.Slog on Go: log lines with the context's logger, a field scope, and typed fields.
module Verify.MogSlog where

import Prelude

import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Ref as Ref
import Go.IO (launchIO_)
import Go.IO.Context (background)
import Go.Log.Slog as Slog
import Mog (runMog)
import Mog.Slog (logInfo, logWarn, withLogFields)

main :: Effect Unit
main = launchIO_ do
  context <- liftEffect do
    logger <- Slog.newLogger (Slog.defaultOptions { output = Slog.Stdout, timestamps = false })
    goContext <- Ref.new background
    pure { logger, goContext }
  void $ runMog context do
    logInfo "started" { port: 8080 }
    withLogFields { request: 7 } do
      logInfo "user registered" { user: 1, email: "ada@example.com" }
      logWarn "login failed" { email: "ada@example.com" }
