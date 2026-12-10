module Verify.GoJWT where

import Prelude

import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Data.Time.Duration (Minutes(..))
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Go.Bytes as Bytes
import Go.Crypto.HMAC (hmacKey)
import Go.IO (launchIO_)
import Go.JWT (Token(..), VerificationKey(..), hs256, keys, signJWT, verifiedClaims, verifyJWT)

type Claims = { sub :: String, roles :: Array String }

main :: Effect Unit
main = do
  token <- signJWT (hs256 secret) { expiresIn: 15.0 # Minutes, audience: "api" } { sub: "ada", roles: [ "admin" ] }
  launchIO_ do
    verified <- verifyJWT @Claims verifier { audience: "api" } token
    wrongAudience <- verifyJWT @Claims verifier { audience: "admin" } token
    forged <- verifyJWT @Claims verifier { audience: "api" } (Token "eyJhbGciOiJub25lIn0.eyJzdWIiOiJhZGEifQ.")
    log (outcome "signed" verified) # liftEffect
    log (outcome "wrong audience" wrongAudience) # liftEffect
    log (outcome "alg none" forged) # liftEffect
  where
  secret = hmacKey (Bytes.fromString "a secret of at least thirty-two bytes!")
  verifier = keys [ HS256Key Nothing secret ]
  outcome label = case _ of
    Right claims -> label <> ": " <> show (verifiedClaims claims)
    Left _ -> label <> ": rejected"
