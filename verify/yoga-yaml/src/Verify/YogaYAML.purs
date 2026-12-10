-- | yoga-yaml on Go: a YAML document read into a record with yoga-json's instances, written back
-- | out, and a syntax error that names its line (the message itself is the YAML library's own). `expected.txt` is what JavaScript prints.
module Verify.YogaYAML where

import Prelude

import Data.Either (Either(..))
import Data.String (Pattern(..), contains)
import Effect (Effect)
import Effect.Console (log)
import Yoga.YAML (readYAML, writeYAML)

type Service = { name :: String, port :: Int, tags :: Array String, debug :: Boolean }

main :: Effect Unit
main = do
  log $ "read: " <> show (readYAML @Service document)
  log $ "write:\n" <> writeYAML { name: "api", port: 8080, tags: [ "go", "purs" ], debug: false }
  log $ "error names line 2: " <> errorNamesLine2 (readYAML @Service "name: api\nport: [unclosed")
  where
  document = "name: api\nport: 8080\ntags:\n  - go\n  - purs\ndebug: false\n"
  errorNamesLine2 = case _ of
    Left errors -> show (contains (Pattern "at line 2:") (show errors))
    Right _ -> "no error"
