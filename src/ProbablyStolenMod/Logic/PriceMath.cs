using System;

namespace ProbablyStolenMod.Logic
{
    // Code in Logic/ must not use game or Unity types: the test project compiles these files
    // on its own (without the game), so CI can unit test them on GitHub's runners.
    // Keep rules and maths here, and keep the game-facing glue in the rest of the mod.
    public static class PriceMath
    {
        /// <summary>Applies a percentage markup and rounds to the nearest whole credit (never below 1).</summary>
        public static int WithMarkup(int basePrice, int markupPercent)
        {
            if (basePrice < 0) throw new ArgumentOutOfRangeException(nameof(basePrice));
            double price = basePrice * (100 + markupPercent) / 100.0;
            return Math.Max(1, (int)Math.Round(price, MidpointRounding.AwayFromZero));
        }
    }
}
