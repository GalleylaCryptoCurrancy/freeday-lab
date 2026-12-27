using Microsoft.VisualStudio.TestTools.UnitTesting;
using Neo.Cryptography.ECC;
using Neo.Network.P2P.Payloads;
using Neo.Network.P2P.Payloads.Conditions;
using Neo.Persistence;
using Neo.SmartContract;
using Neo.VM;
using System;
using System.Diagnostics;
using System.Linq;

namespace Neo.UnitTests.SmartContract
{
    [TestClass]
    public class UT_CW1_Bench
    {
        private static WitnessCondition Or16(bool result)
        {
            var group = ECPoint.Parse("03b209fd4f53a7170ea4444e0cb0a6bb6a53c2bd016926989cf85f9b0fba17a70c", ECCurve.Secp256r1);
            var leaves = Enumerable.Range(0, 15)
                .Select(_ => (WitnessCondition)new GroupCondition { Group = group })
                .Append(new BooleanCondition { Expression = result })
                .ToArray();
            return new OrCondition { Expressions = leaves };
        }

        private static WitnessRule Rule(bool allow, bool result) => new WitnessRule
        {
            Action = allow ? WitnessRuleAction.Allow : WitnessRuleAction.Deny,
            Condition = new AndCondition
            {
                Expressions = Enumerable.Range(0, 15).Select(_ => Or16(true)).Append(Or16(result)).ToArray()
            }
        };

        private static Transaction Tx(UInt160 account, WitnessRule[] rules) => new Transaction
        {
            Version = 0, Nonce = 1, SystemFee = 0, NetworkFee = 0, ValidUntilBlock = 100,
            Attributes = [],
            Signers = [new Signer { Account = account, Scopes = WitnessScope.WitnessRules, Rules = rules }],
            Script = new byte[] { (byte)OpCode.RET },
            Witnesses = []
        };

        [TestMethod]
        public void Bench()
        {
            var snapshot = TestBlockchain.GetTestSnapshotCache().CloneCache();
            var account = UInt160.Parse("0x0000000000000000000000000000000000000001");

            var heavy = Enumerable.Range(0, 15).Select(_ => Rule(false, false)).Append(Rule(true, true)).ToArray<WitnessRule>();
            var simple = Enumerable.Range(0, 15)
                .Select(_ => new WitnessRule { Action = WitnessRuleAction.Deny, Condition = new BooleanCondition { Expression = false } })
                .Append(new WitnessRule { Action = WitnessRuleAction.Allow, Condition = new BooleanCondition { Expression = true } })
                .ToArray<WitnessRule>();

            foreach (var (name, rules) in new[] { ("heavy", heavy), ("simple", simple) })
            {
                using var engine = TestEngineRunner.CreateWithScript(snapshot, new byte[] { (byte)OpCode.NOP }, Tx(account, rules), gas: 100_0000_0000L * 1000);
                // warmup
                for (int i = 0; i < 20; i++) Assert.IsTrue(engine.CheckWitness(account.GetSpan().ToArray()));
                var fee0 = engine.FeeConsumed;
                var sw = Stopwatch.StartNew();
                const int N = 500;
                for (int i = 0; i < N; i++) Assert.IsTrue(engine.CheckWitness(account.GetSpan().ToArray()));
                sw.Stop();
                var feePer = (engine.FeeConsumed - fee0) / N;
                Console.WriteLine($"CW1 {name}: {sw.Elapsed.TotalMilliseconds / N:F4} ms/call feePerCall={feePer} datoshi");
            }
        }
    }
}
