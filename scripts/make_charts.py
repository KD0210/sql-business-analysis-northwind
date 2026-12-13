"""Build the README charts from the saved query results in results/."""
import matplotlib.pyplot as plt
import pandas as pd

BLUE, LIGHT, GREY = "#4C78A8", "#9ECAE9", "#888888"


def style(ax):
    ax.spines[["top", "right"]].set_visible(False)


# Q2: average shipping delay by country (1998)
q2 = pd.read_csv("results/q02.csv").sort_values("avg_days")
fig, ax = plt.subplots(figsize=(8, 4.2))
bars = ax.barh(q2["country"], q2["avg_days"], color=BLUE)
for b, n in zip(bars, q2["total_orders"]):
    ax.text(b.get_width() + 0.15, b.get_y() + b.get_height() / 2, f"{b.get_width():.1f} days  ({n} orders)", va="center", fontsize=9)
ax.set_xlabel("Average days from order to shipment")
ax.set_title("1998 shipping delays by country (countries with 10+ orders, average 5+ days)")
ax.set_xlim(0, 16)
style(ax)
fig.tight_layout()
fig.savefig("images/q02_shipping_delays.png", dpi=150)

# Q6: discounted revenue by category and price band
q6 = pd.read_csv("results/q06.csv")
piv = q6.pivot(index="category_name", columns="price_range", values="total_amount").fillna(0) / 1000
ax = piv.plot(kind="bar", figsize=(9, 4.4), color=[LIGHT, BLUE, "#1F3A5F"], width=0.8)
ax.set_ylabel("Revenue after discount ($ thousands)")
ax.set_xlabel("")
ax.set_title("Revenue by category and price band")
ax.legend(["Below \\$20", "\\$20–\\$50", "Over \\$50"], title="", frameon=False)
plt.xticks(rotation=25, ha="right")
style(ax)
plt.tight_layout()
plt.savefig("images/q06_category_price_bands.png", dpi=150)

# Q9: employee sales vs discount rate
q9 = pd.read_csv("results/q09.csv").sort_values("total_sales_incl_discount")
fig, ax = plt.subplots(figsize=(8.5, 4.4))
colors = [BLUE if p < 8 else "#E45756" for p in q9["total_discount_percentage"]]
bars = ax.barh(q9["full_name"], q9["total_sales_incl_discount"] / 1000, color=colors)
for b, p in zip(bars, q9["total_discount_percentage"]):
    ax.text(b.get_width() + 3, b.get_y() + b.get_height() / 2, f"{p:.1f}% discount", va="center", fontsize=9, color=GREY)
ax.set_xlabel("Total sales after discount ($ thousands)")
ax.set_title("Sales by employee (red = discount rate above 8%)")
ax.set_xlim(0, 290)
style(ax)
fig.tight_layout()
fig.savefig("images/q09_employee_sales.png", dpi=150)
print("charts written to images/")
