module Verify.GoOptparse where

import Prelude

import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Console (log)
import Go.Options.Applicative (Parser, ParserInfo, ParserResult(..), defaultPrefs, execParser, execParserPure, fullDesc, help, helper, info, int, long, metavar, option, progDesc, renderFailure, showDefault, strOption, value, (<**>))

type Greeting = { name :: String, times :: Int }

greeting :: Parser Greeting
greeting = ado
  name <- strOption (long "name" <> metavar "NAME" <> value "Ada" <> help "Who to greet")
  times <- option int (long "times" <> metavar "N" <> value 2 <> showDefault <> help "How often")
  in { name, times }

described :: ParserInfo Greeting
described = info (greeting <**> helper) (fullDesc <> progDesc "Says moin")

main :: Effect Unit
main = do
  parsed <- execParser described
  log ("parsed from no arguments: " <> show parsed)
  case execParserPure defaultPrefs described [ "--help" ] of
    Failure failure -> do
      let text /\ code = renderFailure failure "greet"
      log text
      log ("exit code " <> show code)
    _ -> log "--help parsed"
