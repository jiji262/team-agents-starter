import test from "node:test";
import assert from "node:assert/strict";
import { applyDiscount, total } from "../src/price.js";

test("打折", () => assert.equal(applyDiscount(1000, 20), 800));
test("合计", () => assert.equal(total([{ cents: 100, count: 2 }], 50), 100));
