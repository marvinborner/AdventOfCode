{-# LANGUAGE LambdaCase #-}

import Control.Applicative (some, (<|>))
import Data.Void (Void)
import Linear.V2 (V2 (..))
import Text.Megaparsec hiding (State, between, some, (<|>))
import Text.Megaparsec.Char
import qualified Data.HashMap.Strict as M
import qualified Text.Megaparsec.Char.Lexer as L

type Variable = String
type Coord = V2 Int
type Parser = Parsec Void String

data Term
  = At Coord
  | From Coord Variable
  | CoFrom Variable Coord
  | Between Variable Variable
  | CoBetweenLeft Variable Variable
  | CoBetweenRight Variable Variable
  deriving (Show, Eq)

type Program = [(Variable, Term)]

variable :: Parser Variable
variable = some alphaNumChar

coord :: Parser Coord
coord = V2 <$> int <* char ',' <*> int
 where
  int = L.signed (pure ()) L.decimal

dualize :: (Variable, Term) -> [(Variable, Term)]
dualize (var, term) =
  (var, term) : case term of
    From off other ->
      [(other, CoFrom var off)]
    Between left right ->
      [ (left, CoBetweenLeft var right)
      , (right, CoBetweenRight left var)
      ]
    _ -> []

term :: Parser Term
term =
  choice
    [ At <$> (string "at " *> coord)
    , From <$> coord <* string " from " <*> variable
    , Between
        <$> (string "between " *> variable)
        <* string " and "
        <*> variable
    ]

declaration :: Parser (Variable, Term)
declaration =
  (,) <$> variable <* string " is " <*> term

program :: Parser Program
program = concatMap dualize <$> declaration `sepEndBy` eol <* eof

solve :: Program -> M.HashMap Variable Coord
solve program =
  M.fromList [(var, coord) | (var, _) <- program, At coord <- [resolve (run M.empty) (From 0 var)]]
 where
  run env
    | next == env = env -- converged!
    | otherwise = run next
   where
    next = fst (foldl' step (env, []) program)

  step (env, memo) (var, term) = case term of
    At coord -> unifyVar (At coord)
    From off other -> unifyVar (From off other)
    CoFrom other off -> unifyVar (From (negate off) other)
    Between left right -> between (resolve env (From 0 left)) (resolve env (From 0 right))
    CoBetweenLeft mid right -> coBetween (resolve env (From 0 mid)) (resolve env (From 0 right))
    CoBetweenRight left mid -> coBetween (resolve env (From 0 mid)) (resolve env (From 0 left))
   where
    unifyVar value = (unify env (From 0 var) value, memo)

    memoize between off = case lookup between memo of
      Just (From otherOff other) -> unifyVar (From (off + otherOff) other)
      _ -> (env, (between, From (negate off) var) : memo)

    between (At left) (At right) = unifyVar (At (liftA2 div (left + right) 2))
    between (From leftOff leftUnknown) (From rightOff rightUnknown)
      | leftUnknown == rightUnknown = unifyVar (From (liftA2 div (leftOff + rightOff) 2) leftUnknown)
      | otherwise = memoize
        (Between (min leftUnknown rightUnknown) (max leftUnknown rightUnknown))
        (liftA2 div (leftOff + rightOff) 2)
    between _ _ = (env, memo)

    coBetween (At midCoord) (At coord) = unifyVar (At (2 * midCoord - coord))
    coBetween (From midOff midUnknown) (From off unknown)
      | midUnknown == unknown = unifyVar (From (2 * midOff - off) unknown)
      | otherwise = memoize
        (CoBetweenLeft midUnknown unknown)
        (2 * midOff - off)
    coBetween _ _ = (env, memo)

  resolve env (From off var) = case M.lookup var env of
    Just (At coord) -> At (off + coord)
    Just (From off' var') -> resolve env (From (off + off') var')
    _ -> From off var
  resolve _ known = known

  unify env left right = case (resolve env left, resolve env right) of
    (From leftOff leftUnknown, From rightOff rightUnknown)
      | leftUnknown /= rightUnknown -> M.insert leftUnknown (From (rightOff - leftOff) rightUnknown) env
    (From off unknown, At coord) -> M.insert unknown (At (coord - off)) env
    (At coord, From off unknown) -> M.insert unknown (At (coord - off)) env
    _ -> env

main :: IO ()
main = do
  f <- readFile "input"
  case runParser program "" f of
    Right program -> do
      let program' = solve program
      print $ M.lookup "SHOVEL" program'
      print $ M.lookup "X" program'
    Left err -> print $ errorBundlePretty err
