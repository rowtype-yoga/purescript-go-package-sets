-- | More registry libraries, compiled to Go: one line per package, each printing
-- | what it computed. `expected.txt` is what JavaScript prints for the same program.
module Verify.Libraries where

import Prelude

import Color (lighten, rgb, toHexString)
import Control.Coroutine (Consumer, Producer, consumer, runProcess, ($$))
import Control.Coroutine.Aff (close, emit, produce)
import Control.Monad.Loops (iterateUntilM)
import ConvertableOptions (class ConvertOption, class ConvertOptionsWithDefaults, convertOptionsWithDefaults)
import CSS (body, color, render, renderedSheet, (?))
import Data.Array as Array
import Data.BigInt as BigInt
import Data.Either (Either(..))
import Data.Filterable (partitionMap)
import Data.Fixed (Fixed, P100)
import Data.Fixed as Fixed
import Data.Functor.Mu (Mu, roll)
import Data.Graph as Graph
import Data.HugeNum as HugeNum
import Data.Lens (over, set, traversed, view)
import Data.Lens.Record (prop)
import Data.List as List
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Interpolate (i)
import Data.These (These(..), these)
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Effect.Ref as Ref
import Matryoshka (Algebra, cata)
import Pathy (dir, file, posixPrinter, printPath, rootDir, sandboxAny, (</>))
import Random.LCG (mkSeed)
import Run (extract)
import Run.State (get, modify, runState)
import Test.QuickCheck (Result(..), quickCheckPure)
import Test.QuickCheck.Gen (chooseInt, evalGen, vectorOf)
import Test.QuickCheck.Laws.Data.Eq (checkEq)
import Type.Data.List (type (:>), Nil', isMember)
import Type.Proxy (Proxy(..))
import Yoga.Format (format)

main :: Effect Unit
main = do
  log $ "profunctor-lenses: " <> show (view (prop (Proxy :: _ "name")) language) <> " " <> show (set (prop (Proxy :: _ "year")) 2026 language) <> " " <> show (over traversed (_ * 10) [ 1, 2, 3 ])
  log $ "quickcheck: " <> show (List.length (List.filter passed (quickCheckPure (mkSeed 2026) 100 \(n :: Int) -> n + 0 == n))) <> " " <> show (evalGen (vectorOf 5 (chooseInt 1 6)) { newSeed: mkSeed 7, size: 10 })
  log $ "these: " <> these identity show (\name year -> name <> " " <> show year) (Both "Go" 2009)
  log $ "filterable: " <> show (partitionMap identity [ Left "a", Right 1, Left "b", Right 2 ])
  log $ "graphs: " <> show (Array.fromFoldable (Graph.topologicalSort buildOrder))
  log $ "precise: " <> show (HugeNum.toString <$> ((+) <$> HugeNum.fromString "0.1" <*> HugeNum.fromString "0.2"))
  log $ "bigints: " <> BigInt.toString (BigInt.pow (BigInt.fromInt 2) (BigInt.fromInt 100))
  log $ "fixed-precision: " <> show (Fixed.toString <<< (_ * threeAsFixed) <$> (Fixed.fromString "1.25" :: Maybe (Fixed P100)))
  log $ "pathy: " <> printPath posixPrinter (sandboxAny (rootDir </> dir (Proxy :: _ "src") </> file (Proxy :: _ "Main.purs")))
  log $ "colors: " <> toHexString (lighten 0.2 (rgb 0 125 156))
  log $ "matryoshka: " <> show (cata evaluate (plus (literal 1) (plus (literal 2) (literal 3))))
  log $ "run: " <> show (extract (runState 0 (modify (_ + 20) *> modify (_ * 2) *> get)))
  log $ "interpolate: " <> i "PureScript " 15 " on Go"
  log $ "yoga-format: " <> format @"${language} on ${backend}" { language: "PureScript", backend: "Go" }
  log $ "typelevel-lists: " <> show (isMember (Proxy :: _ Int) (Proxy :: _ (String :> Int :> Nil')))
  log $ "convertable-options: " <> greeting { name: "Go" }
  log $ "css: " <> show (renderedSheet (render (body ? color (rgb 0 125 156))))
  doubled <- iterateUntilM (_ >= 100) (\n -> pure (n * 2)) 1
  log $ "monad-loops: " <> show doubled
  checkEq (Proxy :: _ Int)
  launchAff_ do
    received <- Ref.new [] # liftEffect
    runProcess (countToThree $$ collectInto received)
    collected <- Ref.read received # liftEffect
    log ("coroutines and aff-coroutines: " <> show collected) # liftEffect
  where
  buildOrder = Graph.fromMap (Map.fromFoldable [ "app" /\ (unit /\ List.fromFoldable [ "lib" ]), "lib" /\ (unit /\ List.fromFoldable [ "prelude" ]), "prelude" /\ (unit /\ List.Nil) ])
  threeAsFixed = Fixed.fromInt 3
  passed = case _ of
    Success -> true
    Failed _ -> false

type Language = { name :: String, year :: Int }

language :: Language
language = { name: "PureScript", year: 2013 }

data ExprF next = Literal Int | Add next next

derive instance Functor ExprF

literal :: Int -> Mu ExprF
literal n = roll (Literal n)

plus :: Mu ExprF -> Mu ExprF -> Mu ExprF
plus left right = roll (Add left right)

evaluate :: Algebra ExprF Int
evaluate = case _ of
  Literal n -> n
  Add left right -> left + right

data Greeting = Greeting

instance ConvertOption Greeting field value value where
  convertOption _ _ = identity

greeting :: forall provided. ConvertOptionsWithDefaults Greeting { greeting :: String, name :: String } provided { greeting :: String, name :: String } => provided -> String
greeting provided = do
  let options = convertOptionsWithDefaults Greeting { greeting: "hello", name: "world" } provided
  options.greeting <> ", " <> options.name

countToThree :: Producer Int Aff Unit
countToThree = produce \emitter -> do
  emit emitter 1
  emit emitter 2
  emit emitter 3
  close emitter unit

collectInto :: Ref.Ref (Array Int) -> Consumer Int Aff Unit
collectInto received = consumer \n -> do
  Ref.modify_ (_ <> [ n ]) received # liftEffect
  pure Nothing
