-- | The registry's parsers and pretty printer, compiled to Go: one line per package, each printing
-- | what it computed. `expected.txt` is what JavaScript prints for the same program.
module Verify.Parsers where

import Prelude

import Data.Array as Array
import Data.String.CodeUnits (fromCharArray)
import Dodo as Dodo
import Effect (Effect)
import Effect.Console (log)
import Parsing (runParser)
import Parsing.Combinators (sepBy)
import Parsing.String (string)
import Parsing.String.Basic (intDecimal, skipSpaces)
import PureScript.CST (RecoveredParserResult(..), parseModule)
import PureScript.CST.Types (Module(..), ModuleBody(..))
import StringParser (runParser) as StringParser
import StringParser.CodePoints (anyLetter, char) as StringParser
import StringParser.Combinators (many1, sepBy1) as StringParser

main :: Effect Unit
main = do
  log $ "parsing: " <> show (runParser "1, 2, 3" commaSeparatedInts <#> Array.fromFoldable)
  log $ "string-parsers: " <> show (StringParser.runParser wordsByComma "go,purs" <#> map wordFromLetters >>> Array.fromFoldable)
  log $ "language-cst-parser: " <> declarationCount "module M where\nx = 1\ny = x + 1\n"
  log $ "dodo-printer: " <> Dodo.print Dodo.plainText Dodo.twoSpaces (Dodo.lines [ Dodo.text "go:", Dodo.indent (Dodo.text "build") ])
  where
  commaSeparatedInts = intDecimal `sepBy` (string "," *> skipSpaces)
  wordsByComma = StringParser.sepBy1 (StringParser.many1 StringParser.anyLetter) (StringParser.char ',')
  wordFromLetters = Array.fromFoldable >>> fromCharArray

declarationCount :: String -> String
declarationCount source = case parseModule source of
  ParseSucceeded (Module { body: ModuleBody { decls } }) -> show (Array.length decls) <> " declarations"
  _ -> "did not parse"
