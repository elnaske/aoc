import Data.Array

-- The key observation for solving this problem is that the following has to
-- hold for an instruction to be valid (ignoring wildcards for now):
--
--   barcode[i] == barcode[i % (length instruction)]
--   for all indices i
--
-- E.g., if we have a instruction of length 3 and a barcode of length 7,
-- then:
-- 	barcode[0] == barcode[3] == barcode[6]
-- 	barcode[1] == barcode[4] == barcode[7]
-- 	barcode[2] == barcode[5]
--
-- If we now add wildcard characters, the equality rules loosen somewhat,
-- but if barcode[i] == '?' and barcode[i + k] != '?', then
-- for all future indices we have to compare all indices that come after with
-- the character i + k, not '?'.
-- To do that, we maintain a piece of state, which is what the `Maybe Char`
-- argument `expected` is for.
--
-- I will admit this solution is probably more imperative than it has to be.
-- That is because I had to figure out the algorithm in Python first, then
-- did my best to translate it into Haskell.
matches :: Array Int Char -> Int -> Int -> Int -> Maybe Char -> Bool
matches code n i j expected
  | i >= n = True
  | j >= length code = matches code n (i + 1) (i + 1) Nothing
  | cj /= '?' = case expected of
      Nothing -> matches code n i (j + n) (Just cj)
      Just ci -> (ci == cj) && matches code n i (j + n) expected
  | otherwise = matches code n i (j + n) expected
  where
    cj = code ! j

isValid :: Array Int Char -> Int -> Bool
isValid code n = matches code n 0 0 Nothing

solve :: String -> Int
solve line = head [n | n <- [1 .. length code], isValid code n]
  where
    code = listArray (0, length line - 1) line

main = interact $ show . sum . map solve . words
