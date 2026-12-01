module Verify.GoCsv where

import Prelude

import Data.Either (Either(..))
import Effect (Effect)
import Effect.Console (log)
import Go.Encoding.CSV (defaultReadOptions, defaultWriteOptions, foldRecords, format, writeFile)
import Go.FilePath (FilePath(..))

main :: Effect Unit
main = do
  log (format defaultWriteOptions sales)
  written <- writeFile defaultWriteOptions salesFile sales
  case written of
    Left _ -> log "could not write the file"
    Right _ -> do
      counted <- foldRecords defaultReadOptions countRecord 0 salesFile
      case counted of
        Left _ -> log "could not read the file"
        Right count -> log ("records read back: " <> show count)
  where
  sales = [ [ "region", "amount" ], [ "north", "12" ], [ "south, east", "7" ] ]
  salesFile = FilePath "verify-go-csv.csv"
  countRecord count _ = count + 1
