-- | Finnish coffee price-per-kilo helper by Kahvi Tarjous.
--
-- Compare offers by price per kilo (kilohinta, EUR/kg): pack sizes differ
-- (450 g vs 500 g coffee bags), so shelf price alone is not comparable.
module Kilohinta
  ( Offer (..)
  , RankedOffer (..)
  , pricePerKilo
  , rankOffers
  , cheapestOffer
  , formatEurPerKilo
  ) where

import Data.List (sortOn)

-- | A single offer: name, pack price in EUR, pack weight in grams.
data Offer = Offer
  { offerName :: String
  , offerPrice :: Double
  , offerGrams :: Double
  } deriving (Eq, Show)

-- | An offer together with its computed price per kilo in EUR/kg.
data RankedOffer = RankedOffer
  { rankedOffer :: Offer
  , rankedPricePerKilo :: Double
  } deriving (Eq, Show)

finite :: Double -> Bool
finite x = not (isNaN x || isInfinite x)

-- | Price per kilo: @price * 1000 / grams@.
--
-- Left on invalid input: negative or non-finite price,
-- non-positive or non-finite grams.
pricePerKilo :: Double -> Double -> Either String Double
pricePerKilo price grams
  | not (finite price) || price < 0 =
      Left "price must be a finite number >= 0"
  | not (finite grams) || grams <= 0 =
      Left "grams must be a finite number > 0"
  | otherwise = Right (price * 1000 / grams)

-- | Rank offers cheapest first by price per kilo; ties break by name.
rankOffers :: [Offer] -> Either String [RankedOffer]
rankOffers offers =
  sortOn key <$> traverse rankOne offers
  where
    rankOne offer =
      RankedOffer offer <$> pricePerKilo (offerPrice offer) (offerGrams offer)
    key ranked = (rankedPricePerKilo ranked, offerName (rankedOffer ranked))

-- | The cheapest offer by price per kilo, if any.
cheapestOffer :: [Offer] -> Either String (Maybe RankedOffer)
cheapestOffer offers = do
  ranked <- rankOffers offers
  pure $ case ranked of
    [] -> Nothing
    (best : _) -> Just best

-- | Format an EUR/kg value the Finnish way, e.g. @"12,20 \8364/kg"@.
formatEurPerKilo :: Double -> Either String String
formatEurPerKilo value
  | not (finite value) || value < 0 =
      Left "value must be a finite number >= 0"
  | otherwise =
      Right (map comma (showRounded value) ++ " \8364/kg")
  where
    comma '.' = ','
    comma c = c
    -- Round to two decimals without depending on locale formatting
    -- of the decimal separator.
    showRounded v =
      let cents = round (v * 100) :: Integer
          (euros, rest) = cents `divMod` 100
          restStr = if rest < 10 then '0' : show rest else show rest
      in show euros ++ "." ++ restStr
