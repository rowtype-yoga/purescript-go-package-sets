module Verify.GoCompress where

import Prelude

import Data.Array as Array
import Data.Either (Either(..))
import Effect (Effect)
import Effect.Class (liftEffect)
import Go.Bytes as Bytes
import Go.Compress.Gzip (Level(..))
import Go.Compress.Gzip as Gzip
import Go.Compress.Zlib as Zlib
import Go.IO (launchIO_)
import Go.IO.Console (log, logShow)
import Go.IO.Reader as Reader
import Go.IO.Writer as Writer

main :: Effect Unit
main = launchIO_ do
  let poem = Bytes.fromString "Der Mond ist aufgegangen, die goldnen Sternlein prangen. "
  let verses = Array.fold (Array.replicate 100 poem)
  log (show (Bytes.sizeInt verses) <> " bytes, gzipped " <> show (Bytes.sizeInt (Gzip.compress BestCompression verses)))
  logShow (Bytes.toString <$> Zlib.decompress (Zlib.compress BestSpeed poem))
  buffer <- Writer.newBuffer # liftEffect
  written <- Gzip.withCompressingWriter DefaultCompression (Writer.bufferWriter buffer) \gzip ->
    Writer.writeString gzip "streamed through gzip"
  logShow written
  compressed <- Writer.bufferBytes buffer # liftEffect
  source <- Reader.fromBytes compressed # liftEffect
  Gzip.decompressingReader source >>= case _ of
    Right decompressing -> Reader.readAll decompressing >>= (map Bytes.toString >>> logShow)
    Left failure -> logShow failure
