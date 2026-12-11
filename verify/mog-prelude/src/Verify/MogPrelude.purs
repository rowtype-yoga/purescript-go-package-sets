-- | A service function written with nothing but Mog.Prelude: a capability alias added up with `+`,
-- | an error alias, `throwWhen`, `note`, `mog`, and a record of handlers.
module Verify.MogPrelude where

import Mog.Prelude

import Data.Array as Array
import Effect.Console (log)
import Go.IO (launchIO_)
import Mog (runMog)

type NAMES r = (names :: Array String | r)

type NAME_MISSING r = (nameMissing :: Int | r)

nameAt :: forall r err. Int -> Mog { | NAMES + r } (NAME_MISSING + err) String
nameAt index = do
  { names } <- ask
  log ("looking up " <> show index) # mog
  throwWhen { nameMissing: index } (index < 0)
  Array.index names index # note { nameMissing: index }

main :: Effect Unit
main = launchIO_ do
  found <- runMog { names: [ "Ada" ] } (nameAt 0 # handleErrors { nameMissing: missing })
  absent <- runMog { names: [ "Ada" ] } (nameAt 3 # handleErrors { nameMissing: missing })
  log (shown found <> ", " <> shown absent) # liftEffect
  where
  missing index = pure ("no name at " <> show index)
  shown = either (const "failed") identity
