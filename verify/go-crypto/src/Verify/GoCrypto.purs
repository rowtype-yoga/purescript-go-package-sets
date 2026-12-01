module Verify.GoCrypto where

import Prelude

import Effect (Effect)
import Effect.Console (log)
import Go.Crypto.Hash (Algorithm(..), hashString)

main :: Effect Unit
main = do
  log ("sha256 abc: " <> show (hashString SHA256 "abc"))
  log ("md5 abc: " <> show (hashString MD5 "abc"))
