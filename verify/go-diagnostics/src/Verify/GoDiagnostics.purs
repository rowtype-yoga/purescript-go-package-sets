module Verify.GoDiagnostics where

import Prelude

import Data.Either (either)
import Data.Newtype (un)
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Effect.Exception (error)
import Go.IO (IO, launchIO_, throwIO)
import Go.IO as IO
import Go.Net.HTTP (Address(..), Path(..), URL(..))
import Go.Net.HTTP as HTTP
import Go.Net.HTTP.Health (liveness, markReady, newReadiness, readinessResponse)

main :: Effect Unit
main = launchIO_ do
  readiness <- newReadiness
  let handler request = case HTTP.path request of
        Path "/healthz" -> pure liveness
        _ -> readinessResponse readiness [ { name: "database", check: pure true } ]
  IO.bracket (HTTP.start (Address "127.0.0.1:0") handler # liftEffect >>= either (throwIO <<< error <<< show) pure) HTTP.shutdown \server -> do
    let url route = URL ("http://" <> un Address (HTTP.serverAddress server) <> route)
    show' "healthz" (url "/healthz")
    show' "readyz before ready" (url "/readyz")
    markReady readiness
    show' "readyz when ready" (url "/readyz")
  where
  show' :: String -> URL -> IO Unit
  show' label url = do
    response <- HTTP.get url >>= either (throwIO <<< error <<< show) pure
    log (label <> ": " <> show (HTTP.status response) <> " " <> HTTP.responseBody response) # liftEffect
