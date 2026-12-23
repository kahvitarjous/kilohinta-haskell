# kilohinta (Haskell)

Finnish coffee price-per-kilo helper by Kahvi Tarjous — compare grocery and coffee offers by price per kilo (kilohinta, EUR/kg).

Pack sizes differ (450 g vs 500 g coffee bags are the classic Finnish
example), so the shelf price alone does not tell you which offer is cheaper.
This small library computes price per kilo (`price * 1000 / grams`),
validates its inputs, ranks offers cheapest first, and formats EUR/kg the
Finnish way (decimal comma).

```haskell
import Kilohinta

main :: IO ()
main =
  case rankOffers
         [ Offer "Coffee A" 6.00 500
         , Offer "Coffee B" 5.49 450
         , Offer "Coffee C" 11.00 1000
         ] of
    Left err -> putStrLn err
    Right ranked -> mapM_ printRanked ranked
  where
    printRanked r =
      putStrLn (offerName (rankedOffer r) ++ ": "
                  ++ either id id (formatEurPerKilo (rankedPricePerKilo r)))
-- Coffee C: 11,00 €/kg
-- Coffee A: 12,00 €/kg
-- Coffee B: 12,20 €/kg
```

API: `pricePerKilo :: Double -> Double -> Either String Double`,
`rankOffers`, `cheapestOffer`, `formatEurPerKilo`. Invalid input
(negative price, non-positive or non-finite grams) returns `Left`.

Build/test: prepared for Hackage as `kilohinta` 1.0.0; locally
`cabal test` (only `base` required).

Live calculator and background (Finnish): [Kahvi Tarjous kilohinta](https://kahvitarjous.com/kahvin-kilohinta/)

Version 1.0.0. Maintainer: Kahvi Tarjous <support@kahvitarjous.com>.
MIT license (see LICENSE).
