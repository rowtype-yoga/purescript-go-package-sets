module Verify.GoIO where

import Prelude

import Data.Array as Array
import Data.Maybe (fromMaybe)
import Data.Traversable (for, for_)
import Effect (Effect)
import Go.IO (IO, forkIO, launchIO_)
import Go.IO.Console (log)
import Go.IO.Context (background)
import Go.IO.MVar (newEmptyMVar, putMVar, takeMVar)
import Go.IO.Queue (newQueue, put, take)

main :: Effect Unit
main = launchIO_ do
  squares <- for [ 1, 2, 3, 4 ] (onItsOwnThread square)
  log ("squared on four threads: " <> show squares)
  chunks <- handedOverThroughAQueueOfFourElements [ [ 1, 2, 3 ], [ 4, 5 ], [ 6 ] ]
  log ("chunks through a queue of four elements: " <> show chunks)
  where
  square n = pure (n * n)

-- | Runs the action on a new thread and waits for its answer.
onItsOwnThread :: forall a b. (a -> IO b) -> a -> IO b
onItsOwnThread action input = do
  answer <- newEmptyMVar
  _ <- forkIO (action input >>= putMVar answer)
  takeMVar answer

-- | Puts the chunks, each weighing its length, into a queue on another thread, and takes them.
handedOverThroughAQueueOfFourElements :: Array (Array Int) -> IO (Array (Array Int))
handedOverThroughAQueueOfFourElements chunks = do
  queue <- newQueue 4
  _ <- forkIO (for_ chunks \chunk -> put background queue (length chunk) chunk)
  for chunks \_ -> take background queue <#> fromMaybe []
  where
  length = Array.length
