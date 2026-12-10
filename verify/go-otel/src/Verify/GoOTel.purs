module Verify.GoOTel where

import Prelude

import Control.Monad.Reader (runReaderT)
import Data.Either (either)
import Data.Foldable (for_)
import Data.Maybe (Maybe(..), isJust)
import Data.Newtype (un)
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Effect.Exception (error)
import Go.IO (launchIO_, throwIO)
import Go.IO.Context (background)
import Go.OTel (class ToAttributeValue, Sampler(..), setup, synced)
import Go.OTel.Exporter.Memory as Memory
import Go.OTel.Metric (Counter, counter, increment)
import Go.OTel.Trace (SpanName(..), withSpan, (@~))

newtype Plan = Plan String

derive newtype instance ToAttributeValue Plan

visits :: Counter (plan :: Plan)
visits = counter @"verify.visits" "Visits"

main :: Effect Unit
main = launchIO_ do
  spans <- Memory.spans
  metrics <- Memory.metrics
  _ <- setup { service: "verify", sampler: AlwaysOn, spans: [ synced (Memory.spanExporter spans) ], metrics: [ Memory.metricReader metrics ] } {}
    >>= either (throwIO <<< error <<< show) pure
  runReaderT traced background
  finished <- Memory.finished spans
  for_ finished \span ->
    log (un SpanName (Memory.name span) <> " plan=" <> show (Memory.attribute "plan" span) <> " has parent=" <> show (isJust (Memory.parentSpanId span))) # liftEffect
  count <- Memory.value "verify.visits" metrics >>= either (throwIO <<< error <<< show) pure
  log ("verify.visits: " <> show count) # liftEffect
  where
  traced = withSpan "checkout" { plan: Plan "pro" } do
    pure unit @~ "load cart"
    increment visits { plan: Plan "pro" }
    increment visits { plan: Plan "free" }
