-- | Mog.Layer on Go: layers built in the order their needs ask for, the program run with what
-- | they provide, and the scoped one released at the end.
module Verify.MogLayer where

import Prelude

import Data.Either (Either(..))
import Effect (Effect)
import Effect.Class (class MonadEffect, liftEffect)
import Effect.Console (log)
import Go.IO (launchIO_)
import Mog (ask)
import Mog.Layer (MogLayer, layer, runLayers, scopedLayer, wireLayers)

main :: Effect Unit
main = launchIO_ do
  outcome <- runLayers (wireLayers { database: databaseLayer, config: configLayer }) program
  say case outcome of
    Left _ -> "failed"
    Right address -> "result: " <> address
  where
  program = ask <#> \{ database } -> database <> "/users"

configLayer :: MogLayer () () (config :: String)
configLayer = layer do
  say "build config"
  pure { config: "prod" }

databaseLayer :: MogLayer (config :: String) () (database :: String)
databaseLayer = scopedLayer open \_ -> say "close database"
  where
  open = do
    { config } <- ask
    say "open database"
    pure { database: "db:" <> config }

say :: forall m. MonadEffect m => String -> m Unit
say text = log text # liftEffect
