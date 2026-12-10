module Verify.GoWebSocket where

import Prelude

import Data.Either (Either(..))
import Effect (Effect)
import Effect.Class (liftEffect)
import Go.IO (IO, launchIO_)
import Go.IO.Console (log, logShow)
import Go.Net.HTTP (Address(..), URL(..))
import Go.Net.HTTP as HTTP
import Go.Net.WebSocket (CloseReason(..), Connection, defaultAcceptOptions, normalClosure)
import Go.Net.WebSocket as WebSocket

main :: Effect Unit
main = launchIO_ do
  started <- HTTP.start (Address "127.0.0.1:0") (\_ -> pure (WebSocket.accept defaultAcceptOptions echo)) # liftEffect
  case started of
    Left failure -> logShow failure
    Right server -> do
      talkTo (URL ("ws://" <> show' (HTTP.serverAddress server)))
      HTTP.shutdown server
      log "shut down"
  where
  show' (Address address) = address

echo :: Connection -> IO Unit
echo connection = WebSocket.receive connection >>= case _ of
  Right message -> WebSocket.send connection message *> echo connection
  Left _ -> pure unit

talkTo :: URL -> IO Unit
talkTo url = WebSocket.dial url >>= case _ of
  Left failure -> logShow failure
  Right connection -> do
    _ <- WebSocket.sendText connection "moin"
    WebSocket.receive connection >>= logShow
    void (WebSocket.close normalClosure (CloseReason "done") connection)
