import { total } from "./price.js";

const orders = [];

export function addOrder({ id, buyer, items, percent = 0, at }) {
  const order = { id, buyer, items, percent, at, cents: total(items, percent) };
  orders.push(order);
  return order;
}

export function listOrders() {
  return orders;
}
