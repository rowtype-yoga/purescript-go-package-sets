module Verify.GoStrings where

import Prelude

import Effect (Effect)
import Effect.Console (log)
import Go.Strings.Builder as Builder

main :: Effect Unit
main = do
  builder <- Builder.newWithCapacity 16
  Builder.append "go" builder
  Builder.appendChar '-' builder
  Builder.appendInt 42 builder
  text <- Builder.toString builder
  size <- Builder.length builder
  log (text <> " " <> show size)
