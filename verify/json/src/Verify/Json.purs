-- | The registry's JSON libraries and codecs, compiled to Go: one line per package, each printing
-- | what it computed. `expected.txt` is what JavaScript prints for the same program.
module Verify.Json where

import Prelude

import Data.Argonaut.Core (stringify)
import Data.Argonaut.Decode (decodeJson, printJsonDecodeError)
import Data.Argonaut.Decode.Generic (genericDecodeJson)
import Data.Argonaut.Encode (encodeJson)
import Data.Argonaut.Encode.Generic (genericEncodeJson)
import Data.Argonaut.Parser (jsonParser)
import Data.Argonaut.Prisms (_Number)
import Data.Codec as Codec
import Data.Codec.Argonaut as CA
import Data.Codec.Argonaut.Record as CAR
import Data.Codec.JSON as CJ
import Data.Codec.JSON.Record as CJR
import Data.Either (Either(..), either)
import Data.Generic.Rep (class Generic)
import Data.Lens (preview)
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Console (log)
import JSON as JSON

main :: Effect Unit
main = do
  log $ "json: " <> show (JSON.parse "[1,2]" <#> JSON.print)
  log $ "argonaut-codecs: " <> argonautRoundTrip
  log $ "argonaut-generic: " <> stringify (genericEncodeJson (Gopher "Ada")) <> " " <> show (genericDecodeJson (genericEncodeJson (Gopher "Ada")) == Right (Gopher "Ada"))
  log $ "argonaut-traversals: " <> show (jsonParser "42" # either (const Nothing) (preview _Number))
  log $ "codec-argonaut: " <> codecArgonautRoundTrip
  log $ "codec-json: " <> codecJsonRoundTrip
  where
  argonautRoundTrip = do
    let json = encodeJson language
    stringify json <> " " <> either printJsonDecodeError show (decodeJson json :: Either _ Language)
  codecArgonautRoundTrip = do
    let codec = CAR.object "Language" { name: CA.string, year: CA.int }
    either CA.printJsonDecodeError show (CA.decode codec (CA.encode codec language))
  codecJsonRoundTrip = do
    let codec = CJR.object { name: CJ.string, year: CJ.int }
    JSON.print (Codec.encode codec language) <> " " <> either show show (CJ.decode codec (CJ.encode codec language))

type Language = { name :: String, year :: Int }

language :: Language
language = { name: "PureScript", year: 2013 }

data Gopher = Gopher String

derive instance Generic Gopher _
derive instance Eq Gopher
