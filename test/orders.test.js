import test from "node:test";
import assert from "node:assert/strict";
import { addOrder } from "../src/orders.js";

test("下单时算好金额", () => {
  const order = addOrder({ id: 1, buyer: "a", items: [{ cents: 300, count: 1 }], at: 1 });
  assert.equal(order.cents, 300);
});
