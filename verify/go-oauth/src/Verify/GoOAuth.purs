module Verify.GoOAuth where

import Prelude

import Data.Array as Array
import Data.Foldable (for_)
import Data.String (Pattern(..))
import Data.String as String
import Effect (Effect)
import Effect.Console (log)
import Go.OAuth2 (ClientId(..), ClientSecret(..), Scope(..), authorizationURL, newPKCEVerifier, newState)

-- | The authorization URL of a PKCE login, without its random state and code challenge.
main :: Effect Unit
main = do
  state <- newState
  verifier <- newPKCEVerifier
  let parts = String.split (Pattern "?") (authorizationURL client state verifier)
  for_ (Array.take 1 parts) log
  for_ (Array.sort (Array.filter fixed (Array.concatMap (String.split (Pattern "&")) (Array.drop 1 parts)))) log
  where
  client =
    { clientId: ClientId "app"
    , clientSecret: ClientSecret "secret"
    , authorizationEndpoint: "https://auth.example/authorize"
    , tokenEndpoint: "https://auth.example/token"
    , redirectURL: "https://app.example/callback"
    , scopes: [ Scope "openid", Scope "email" ]
    }
  fixed parameter = not (String.contains (Pattern "state=") parameter || String.contains (Pattern "code_challenge=") parameter)
