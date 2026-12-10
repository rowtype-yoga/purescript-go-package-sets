-- | Registry libraries whose foreign imports are JavaScript and that googoo implements in Go,
-- | compiled to Go: one line per package, each printing what it computed. `expected.txt` is what
-- | JavaScript prints for the same program.
module Verify.JsLibraries where

import Prelude

import Data.Either (Either, either)
import Data.Formatter.Number (formatNumber)
import Data.Generic.Rep (class Generic)
import Data.Maybe (Maybe(..))
import Data.Show.Generic (genericShow)
import Data.String.Extra (levenshtein)
import Data.UInt (fromInt, toNumber)
import Data.Undefined.NoProblem (Opt, toMaybe)
import Data.Undefined.NoProblem.Closed as Closed
import Debug (traceM)
import Effect (Effect)
import Effect.Console (log)
import JSURI (decodeURIComponent, encodeURIComponent)
import Record.Studio.SingletonRecord (value)
import Routing.Duplex (RouteDuplex', int, parse, print, root, segment, string)
import Routing.Duplex.Generic (noArgs, sum)
import Routing.Duplex.Generic.Syntax ((/))
import Routing.Duplex.Parser (RouteError)
import URI.Query as Query
import Untagged.Union (type (|+|), asOneOf, getLeft, getRight)

data Route = Home | Post Int | Tagged String

derive instance Generic Route _
instance Show Route where
  show = genericShow

route :: RouteDuplex' Route
route = root $ sum { "Home": noArgs, "Post": "post" / int segment, "Tagged": "tag" / string segment }

type Options = { name :: String, size :: Opt Int }

main :: Effect Unit
main = do
  log $ "js-uri: " <> show (encodeURIComponent "a b/é*") <> " " <> show (decodeURIComponent "%E2%82") <> " " <> show (decodeURIComponent "%E2%82%AC")
  log $ "routing-duplex: " <> print route (Tagged "x/y ü") <> " " <> show (parse route "/post/12" :: Either RouteError Route) <> " " <> show (parse route "/tag/%zz" :: Either RouteError Route)
  log $ "uri: " <> Query.print (Query.fromString "a=b c&d")
  log $ "formatters: " <> either identity identity (formatNumber "0,0.00" 1234567.891) <> " " <> either identity identity (formatNumber "0.00" 100.1)
  log $ "strings-extra: " <> show (levenshtein "kitten" "sitting") <> " " <> show (levenshtein "😀x" "😁x")
  log $ "uint: " <> show (fromInt (-1)) <> " " <> show (toNumber (fromInt 7 * fromInt (-1)))
  log $ "untagged-union: " <> show (getLeft union) <> " " <> show (getRight union)
  log $ "undefined-is-not-a-problem: " <> show (toMaybe (Closed.coerce { name: "n" } :: Options).size) <> " " <> show (toMaybe (Closed.coerce { name: "n", size: 3 } :: Options).size)
  log $ "record-studio: " <> value { only: "one" }
  traceM { debug: Just 1 }
  where
  union = asOneOf "text" :: Int |+| String
