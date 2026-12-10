module Verify.GoConfig where

import Prelude

import Effect (Effect)
import Effect.Console (log)
import Go.Config.DotEnv as DotEnv
import Go.Config.TOML as TOML
import Go.Config.YAML as YAML

main :: Effect Unit
main = do
  log (show (YAML.decode @{ server :: { host :: String, port :: Int } } "base: &base {host: localhost, port: 80}\nserver:\n  <<: *base\n  port: 8080\n"))
  log (show (TOML.decode @{ title :: String, owner :: { born :: String } } "title = \"app\"\n[owner]\nborn = 1979-05-27\n"))
  log (show (YAML.decode @{ port :: Int } "port: [1\n"))
  log (show (map (map _.name) (DotEnv.parse "export HOST=localhost\nURL=http://$HOST/\n")))
