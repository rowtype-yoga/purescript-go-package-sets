module Verify.GoEncoding where

import Prelude

import Effect (Effect)
import Effect.Console (log, logShow)
import Go.Bytes as Bytes
import Go.Encoding.Base32 as Base32
import Go.Encoding.Base64 (Encoding(..))
import Go.Encoding.Base64 as Base64
import Go.Encoding.Hex as Hex

main :: Effect Unit
main = do
  log (Base64.encodeString StdEncoding "moin 👋")
  log (Base64.encode RawURLEncoding (Bytes.fromArray [ 251, 255, 191 ]))
  logShow (Base64.decodeString StdEncoding "bW9pbiDwn5GL")
  log (Base32.encodeString Base32.StdEncoding "moin")
  log (Hex.encodeString "moin")
  logShow (Hex.decode "6d6f696g")
