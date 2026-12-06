using System;
using ProbablyStolenMod.Logic;
using Xunit;

namespace ProbablyStolenMod.Tests
{
    // Example unit tests for game-independent code in src/<Mod>/Logic/. Replace with your own.
    public class LogicTests
    {
        [Theory]
        [InlineData(100, 0, 100)]
        [InlineData(100, 25, 125)]
        [InlineData(10, 15, 12)]     // 11.5 rounds away from zero
        [InlineData(1, -90, 1)]      // never below 1
        public void WithMarkup_rounds_and_clamps(int basePrice, int markup, int expected)
        {
            Assert.Equal(expected, PriceMath.WithMarkup(basePrice, markup));
        }

        [Fact]
        public void WithMarkup_rejects_negative_prices()
        {
            Assert.Throws<ArgumentOutOfRangeException>(() => PriceMath.WithMarkup(-1, 0));
        }
    }
}
