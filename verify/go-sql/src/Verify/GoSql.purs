module Verify.GoSql where

import Prelude

import Data.Either (Either(..))
import Data.Foldable (for_)
import Effect (Effect)
import Effect.Class (liftEffect)
import Go.Database.SQL (SQL(..))
import Go.Database.SQL as SQL
import Go.Database.SQL.SQLite as SQLite
import Go.Database.SQL.Typed (executeMutation, executeSql)
import Go.IO (launchIO_)
import Go.IO.Console (log)
import Yoga.SQL.Types (int, sql, str, (^))

main :: Effect Unit
main = launchIO_ do
  opened <- SQLite.openInMemory # liftEffect
  for_ opened \db -> do
    _ <- SQL.execute (SQL "CREATE TABLE people (name TEXT PRIMARY KEY, age INTEGER NOT NULL)") [] db
    for_ [ { name: "Ada", age: 36 }, { name: "Grace", age: 85 }, { name: "Ada", age: 37 } ] \person ->
      executeMutation insert person db >>= case _ of
        Right count -> log ("inserted " <> show count)
        Left error -> log (show error)
    people <- executeSql @_ @{ name :: String, age :: Int } olderThan { age: 40 } db
    log (show people)
  where
  insert = sql ("INSERT INTO people VALUES (" ^ str @"name" ^ ", " ^ int @"age" ^ ")")
  olderThan = sql ("SELECT name, age FROM people WHERE age > " ^ int @"age")
