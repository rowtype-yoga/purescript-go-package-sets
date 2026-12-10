module Verify.GoArchive where

import Prelude

import Data.Either (Either(..))
import Data.Foldable (for_)
import Effect (Effect)
import Effect.Class (liftEffect)
import Go.Archive (EntryName(..))
import Go.Archive.Tar (Compression(..))
import Go.Archive.Tar as Tar
import Go.Archive.Zip as Zip
import Go.Bytes as Bytes
import Go.FilePath (FilePath(..))
import Go.IO (IO, launchIO_)
import Go.IO.Console (log, logShow)
import Go.OS as OS
import Go.Path.Filepath as Filepath

main :: Effect Unit
main = launchIO_ do
  temporary <- OS.tempDir # liftEffect
  OS.mkdirTemp temporary "verify-go-archive-" # liftEffect >>= case _ of
    Left failure -> logShow failure
    Right directory -> do
      archiveIn directory
      void (OS.removeAll directory # liftEffect)

archiveIn :: FilePath -> IO Unit
archiveIn directory = do
  let notes = [ { name: EntryName "notes/monday.txt", contents: Bytes.fromString "moin" } ]
  _ <- Zip.create zip notes
  Zip.entries zip >>= case _ of
    Right entries -> for_ entries \{ name, size } -> log (show name <> " " <> show size)
    Left error -> logShow error
  Zip.extract zip unpacked >>= logShow
  _ <- Tar.createFromDirectory Gzipped tarball unpacked
  Tar.readEntry Gzipped (EntryName "notes/monday.txt") tarball >>= (map Bytes.toString >>> logShow)
  where
  zip = Filepath.join [ directory, FilePath "notes.zip" ]
  unpacked = Filepath.join [ directory, FilePath "unpacked" ]
  tarball = Filepath.join [ directory, FilePath "unpacked.tar.gz" ]
