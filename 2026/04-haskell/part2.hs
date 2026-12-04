import Data.Array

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

-- We can keep the algorithm from part 1 the same if we join all the lines,
-- but not before removing the newline characters of course.
trim :: String -> String
trim line
  | last line == '\n' = init line
  | otherwise = line

main = interact $ show . solve . concatMap trim . words
