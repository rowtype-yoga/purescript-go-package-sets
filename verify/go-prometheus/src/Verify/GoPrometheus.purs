module Verify.GoPrometheus where

import Prelude

import Control.Monad.Reader (runReaderT)
import Data.Array as Array
import Data.Either (either)
import Data.Foldable (for_)
import Data.Newtype (un)
import Data.String (Pattern(..))
import Data.String as String
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Effect.Exception (error)
import Go.IO (launchIO_, throwIO)
import Go.IO as IO
import Go.IO.Context (background)
import Go.Net.HTTP (Address(..), URL(..))
import Go.Net.HTTP as HTTP
import Go.OTel (class ToAttributeValue, Sampler(..), setup)
import Go.OTel.Metric (Counter, counter, increment)
import Go.Prometheus as Prometheus

newtype Shop = Shop String

derive newtype instance ToAttributeValue Shop

orders :: Counter (shop :: Shop)
orders = counter @"verify.orders" "Orders placed"

main :: Effect Unit
main = launchIO_ do
  prometheus <- Prometheus.new { runtime: false } >>= either (throwIO <<< error <<< show) pure
  _ <- setup { service: "verify", sampler: AlwaysOn, spans: [], metrics: [ Prometheus.metricReader prometheus ] } {}
    >>= either (throwIO <<< error <<< show) pure
  runReaderT (increment orders { shop: Shop "berlin" } *> increment orders { shop: Shop "berlin" }) background
  IO.bracket (HTTP.start (Address "127.0.0.1:0") (\_ -> pure (Prometheus.metricsResponse prometheus)) # liftEffect >>= either (throwIO <<< error <<< show) pure) HTTP.shutdown \server -> do
    scraped <- HTTP.get (URL ("http://" <> un Address (HTTP.serverAddress server) <> "/metrics")) >>= either (throwIO <<< error <<< show) pure
    log ("status: " <> show (HTTP.status scraped)) # liftEffect
    for_ (Array.filter (String.contains (Pattern "verify_orders")) (String.split (Pattern "\n") (HTTP.responseBody scraped))) \line ->
      log line # liftEffect
