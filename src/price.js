// 金额一律用分，都是整数
export function applyDiscount(cents, percent) {
  return Math.round((cents * (100 - percent)) / 100);
}

export function total(items, percent = 0) {
  const sum = items.reduce((all, item) => all + item.cents * item.count, 0);
  return applyDiscount(sum, percent);
}
