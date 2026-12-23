module Main (main) where

import Kilohinta
import System.Exit (exitFailure)
import System.IO (hPutStrLn, stderr)

approx :: Double -> Double -> Bool
approx a b = abs (a - b) < 1.0e-9

check :: String -> Bool -> IO ()
check label ok
  | ok = putStrLn ("ok - " ++ label)
  | otherwise = do
      hPutStrLn stderr ("FAIL - " ++ label)
      exitFailure

isLeft :: Either a b -> Bool
isLeft (Left _) = True
isLeft _ = False

main :: IO ()
main = do
  check "500 g at 6.00 EUR is 12.00 EUR/kg" $
    either (const False) (`approx` 12.00) (pricePerKilo 6.00 500)
  check "450 g at 5.49 EUR is 12.20 EUR/kg" $
    either (const False) (`approx` 12.20) (pricePerKilo 5.49 450)
  check "negative price rejected" (isLeft (pricePerKilo (-1) 500))
  check "zero grams rejected" (isLeft (pricePerKilo 6 0))
  check "NaN grams rejected" (isLeft (pricePerKilo 6 (0 / 0)))
  let offers =
        [ Offer "Coffee A" 6.00 500
        , Offer "Coffee B" 5.49 450
        , Offer "Coffee C" 11.00 1000
        ]
  check "ranking cheapest first" $
    case rankOffers offers of
      Right ranked ->
        map (offerName . rankedOffer) ranked
          == ["Coffee C", "Coffee A", "Coffee B"]
      Left _ -> False
  check "cheapest of empty is Nothing" $
    cheapestOffer [] == Right Nothing
  check "Finnish formatting" $
    formatEurPerKilo 12.2 == Right "12,20 \8364/kg"
  putStrLn "kilohinta haskell: all tests passed"
