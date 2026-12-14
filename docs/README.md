# Why Late Deliveries Tripled, and Where Operations Should Act

**Delivery reliability analysis of about 96K delivered Olist orders (SQL Server, Power BI, Excel)**

---

## 1. Headline answer

- **The question:** Delivery reliability on the Olist marketplace appears to have deteriorated. How bad is it, where does it sit, who or what is behind it, and what does it do to customers?
- **The answer:** On the same months, the late rate **nearly tripled**, from **2.9%** (January to August 2017) to **8.5%** (January to August 2018), and the confidence intervals do not overlap. The typical late order barely changed (median 6 to 7 days), so the problem got **broader, not deeper**. It is **regional and persistent**, it shows up in the **carrier stage** even when the seller handed over on time, and customer reviews fall off a cliff once an order is more than about 3 days late.
- **The recommendation:** Act on **regional carrier performance and promise windows** in the persistently late states, and manage to a **"no more than 3 days late" threshold** rather than to average delay. Seller-level targeting is a weaker lever, because lateness does not persist at the level of individual sellers.
- **What it is worth:** about **R$1.06M a year** of seller revenue sits on late orders (measured exposure, not loss), and about **R$214K a year** of it is *excess* concentrated in persistently late states. Under the impact model's **assumed** inputs, no lever pays for itself in the Base case on refund and support savings alone (Plan A net about -R$23.5K a year; break-even avoidable shares above 100%), so the case for acting rests on benefits this dataset cannot price. See [section 6](#6-what-it-is-worth).
- **What is not established:** cause. Everything here is descriptive and associational. See [Limitations](#10-assumptions-and-limitations).

---

## 2. The request

From: Head of Marketplace Operations
To: Data Analytics (you)
Subject: Delivery performance review: need findings by end of next week

Hi,

We've had a rise in customer complaints and I keep hearing "delivery" as the reason, but I can't tell if it's a real pattern or a few loud cases. Before I take this to the leadership meeting, I need you to look into it properly.

What I need to know

How bad is the delivery problem, and is it getting better or worse?
Where is it concentrated: particular regions, categories, or sellers?
Is the problem on the seller side (late handover), the carrier side (slow transit), or are we promising dates we can't meet?
Does late delivery actually hurt customer satisfaction and repeat business, or are we just assuming it does?
What is it costing us, and what would it be worth to fix the worst of it?

What I'd like back

A one-page summary memo I can read in five minutes and forward to leadership.
A dashboard I can open and filter myself, ideally three pages: headline numbers, where it breaks, and a seller view.
A simple impact model in Excel where I can change the assumptions and see the effect (I don't trust a single number).
Your recommendations, ranked, with a rough cost and expected benefit for each, and how we'd know it worked.
A short note on data limitations and anything you assumed, so I know how much weight to put on the numbers.
The supporting work (queries and analysis) saved somewhere your colleagues can reproduce it.

Constraints and preferences

I'm not technical. Please explain things plainly and tell me what to do, not just what you found.
We don't have cost or margin data for this. Where you need an assumption, state it and show me what happens if it's wrong.
If the data can't answer one of my questions, say so rather than stretching it.
I'd rather see three solid findings than twenty observations.
Don't tell me "reviews are lower when deliveries are late." I know that. Tell me how much, for whom, and what we should do about it.

Timeline
Draft findings in 5 working days, final in 8. I'd like a quick check-in on day 3 so we can adjust if the data takes you somewhere unexpected.

Thanks,
Head of Marketplace Operations

---

The analysis is organised around five questions, which map to the sections below:

| # | Question | Where answered |
|---|---|---|
| 1 | How bad is lateness, and is it changing? | [4.1](#41-how-bad-and-is-it-changing) |
| 2 | Where is it concentrated, and does that persist? | [4.2](#42-where-is-it-concentrated-and-does-it-persist) |
| 3 | Is it the seller, the carrier or the promise? | [4.3](#43-seller-carrier-or-promise) |
| 4 | What does it do to customer satisfaction and repeat business? | [4.4](#44-what-lateness-does-to-reviews) and [4.5](#45-repeat-business) |
| 5 | What is it worth, and what would fixing it cost? | [6](#6-what-it-is-worth) |

---

## 3. Key findings

1. **Late deliveries nearly tripled on the same months.** Late rate 2.93% (95% interval 2.71 to 3.17%) in January to August 2017 versus 8.53% (8.30 to 8.77%) in January to August 2018. The problem got broader, not deeper: late orders grew about **7.8 times** while delivered orders grew about **2.7 times**, yet the median delay moved only from 6 to 7 days.
2. **It is regional and persistent, and it sits in the carrier stage's tail.** Among orders where the seller handed over on time, the share whose transit exceeded the allowed carrier window rose from **4.7% to 12.2%** nationally, in 23 of the 25 states shown. States flagged as later than average in 2017 ran a **15.1%** late rate in 2018, against **6.1%** for the rest.
3. **Reviews collapse past about 3 days late.** The 1-star share rises from about 8% for orders delivered on the estimated date to **25%** at 1 to 3 days late and **58%** at 4 to 7 days late, then plateaus near 71%. Late orders are about **7% of reviews but about 37% of 1-star reviews**.
4. **The revenue at stake is measurable, but refunds and support savings alone do not justify the fixes.** In 2018 a late order carried about R$149 of seller revenue, roughly 10% more than an on-time order (R$136), so about R$1.06M a year of revenue sits on late orders. About 59% of 2018 late revenue is *excess* over the 2017 rate. Under the model's assumed inputs, no lever pays back in the Base case; see [section 6](#6-what-it-is-worth).

---

## 4. Analysis and results

### 4.1 How bad, and is it changing?

**Like-for-like comparison (delivered orders, grouped by delivery month, January to August in both years):**

| | Jan to Aug 2017 | Jan to Aug 2018 |
|---|---|---|
| Delivered orders | 20,596 | 55,214 |
| Late orders | 604 | 4,710 |
| Late rate | 2.93% (2.71 to 3.17%) | 8.53% (8.30 to 8.77%) |
| Median delay, late orders | 6 days | 7 days |
| 90th percentile delay, late orders | 21 days | 23 days |
| Average delay, late orders | 9.59 days | 10.59 days |
| Share of late orders more than 30 days late | 4.14% | 5.31% |

- **The increase in late rate is statistically significant.** The intervals do not overlap. This is the only comparison in the project where the word "significant" is justified.
- **It looks like a step-up that began in late 2017:** about 2.9% (January to August 2017), about 5.7% (September to December 2017, 1,158 late of 20,334 delivered), then 8.5% (January to August 2018).
- **Broader, not deeper.** The share of late orders more than 30 days late rose from 4.1% to 5.3%, but the intervals overlap, so this is not called significant.
- **The full-year comparison understated the change.** Comparing full-year 2017 (4.30%, 1,762 of 40,930) with January to August 2018 (8.53%) gives a "doubling", because the second half of 2017 was already elevated. The like-for-like comparison replaces it. Starting the window in March instead of January gave the same picture.
- **Monthly pattern is not uniformly worse.** 2018 is higher in April, May and July, but lower in March, June and August.
- **The flat yearly average delay was one month.** Including September 2017, average delay among late orders looks flat across years (10.19 versus 10.59 days); excluding it, it is 8.30 versus 10.59 days. See [September 2017](#the-september-2017-cluster).

**Promise versus actual lead time (all delivered orders):**

- Promised lead time is stable at roughly 23 to 28 days, actual lead time roughly 11 to 15 days, and the average buffer about 10 to 13 days early. Lateness is therefore a **tail problem, not an average problem**.
- In early 2018, actual lead time rose by about 3 to 4 days while the promise stayed flat, so the cushion narrowed to roughly 8 days around spring, then widened again in mid-2018, in line with the dip in late rate.
- On January to August monthly data, average promised lead time fell from about 26.0 to 23.8 days while average actual lead time rose from about 11.7 to 12.7 days, so the buffer narrowed from both sides. Nationally the *median* promise barely moved (see 4.3), so treat this as "both moved", not as a split of cause.

**Data artifacts handled:**

- **Right-censoring at the end of the data.** The late rate reaches 100% in the last months of 2018 (lead time near 115 days) because only a handful of extreme stragglers are delivered after the data cutoff. Trend charts therefore end at **August 2018**.
- **Late 2016** months rest on very few orders and are excluded (2016 has only 272 orders).
- **Monthly volume is shown beside every monthly rate**, and monthly rates carry 95% Wilson intervals. Yearly figures are computed from order counts, never as averages of monthly rates.

#### The September 2017 cluster

33 orders delivered in September 2017 were more than 30 days late. They were **purchased between February and July 2017** (11 in March alone), so this is a backlog of long-stuck orders arriving in one month, not a surge of new failures.

- No seller or category explains it (the top seller has 3 of the 33 orders; the top categories 3 each).
- Remote states are over-represented directionally (Bahia holds 18% of the cluster against 4.7% of volume), but counts per state are only 2 to 6, so this is a pattern, not a finding.
- **Decision:** treated as a one-off, shown with and without September 2017, and no recommendation is based on it. Not investigated further.

#### The 100+ day outliers

Delivered orders with a delay of 50 days or more (**121 orders**) were checked for date errors (delivery, estimate, approval or handover before purchase; handover after delivery; missing approval or handover dates).

- No date-entry errors cluster in these orders, so there is **no basis for excluding them**.
- About **95%** (115 orders) spent more than 30 days in transit after handover to the carrier; 3 were slow at handover only and 3 were slow at both stages.
- Reading: the extreme delays are genuine and sit almost entirely in the carrier stage. This covers only these 121 orders and does not by itself explain the broader rise.

### 4.2 Where is it concentrated, and does it persist?

**Method (all code run):**

- Window January 2017 to August 2018, delivered orders, minimum 30 orders per entity.
- **Lift** = entity share of late orders divided by entity share of orders (equivalently, entity late rate divided by overall late rate). 1.0 is a fair share. It sees frequency only; the late score also sees severity.
- Entities are ranked by volume first, then checked for disproportionate lateness. This replaces an earlier ranking by number of delays, which selected on the outcome (see [dead ends](#9-dead-ends-and-what-surprised-me)).
- Dispersion beyond chance is measured with funnel plots (late rate against volume, with 95% and 99.8% limits, and a widened-limits version) flag entities later than chance explains.
- Sellers and categories use an **order-and-entity pair** counting rule: an order with items from two sellers appears under both.

**Funnel plots (late rate against volume, January 2017 to August 2018):**

![Funnel plot: late rate by state](images/funnel_late_rate_by_state.png)

![Funnel plot: late rate by product category](images/funnel_late_rate_by_category.png)

![Funnel plot: late rate by seller](images/funnel_late_rate_by_seller.png)

**Persistence check: do the worst entities stay the worst?** Period 1 is 2017 and period 2 is January to August 2018. An entity is flagged when it has at least 30 orders and the lower end of its 95% interval for late rate is above that period's overall late rate. Only entities with at least 30 orders in both periods are compared.

| Dimension | Eligible entities | Flagged in 2017 | Late rate in Jan to Aug 2018, flagged (lift) | Late rate, not flagged (lift) | All eligible |
|---|---|---|---|---|---|
| States | 25 | 12 | **15.1%** (1.77) | 6.1% (0.71) | 8.5% |
| Sellers | 187 | 17 | **11.4%** (1.25) | 8.7% (0.95) | 9.1% |
| Product categories | 50 | 6 | 8.8% (1.03) | 8.5% (0.99) | 8.5% |

**Top-10 overlap** (how many of the 10 highest late-rate entities appear in both periods, against what random lists would give):

| Dimension | Eligible | Overlap | Expected by chance |
|---|---|---|---|---|
| States | 25 | 6 | 4.0 |
| Categories | 50 | 3 | 2.0 |
| Sellers | 187 | 1 | 0.5 | 


**Reading:**

- **States persist strongly.** Flagged states had a 2018 late rate about two and a half times that of unflagged states. The geography of lateness is a stable feature, which supports regional action.
- **Sellers persist modestly.** Flagged sellers stayed somewhat later than average (lift 1.25), but the exact worst-10 list barely overlaps. The flag-based comparison is more reliable than the top-10 overlap, because the top-10 list ranks on raw late rate, which is very noisy at around 30 orders.
- **Categories show no persistence.** Category is not a useful lever on its own.
- None of the top-10 overlaps is clearly beyond chance on its own, which is why the flagged-versus-unflagged comparison carries the conclusions.

### 4.3 Seller, carrier or promise?

**Cause breakdown (method run).** Each delivered order in January to August of both years gets one label: (1) late with seller handover late, (2) late with seller on time (carrier or promise), (3) on time despite late handover, (4) on time with handover on time. Handover is late when the carrier handover is after the latest shipping limit date among the order's items, in whole days. Causes 1 and 2 together are the late rate. The four labels cover every delivered order in the window (20,596 in 2017 and 55,214 in 2018), so no orders were excluded for missing item rows or carrier dates.

| Cause | Orders 2017 | Orders 2018 | Share of delivered 2017 | Share of delivered 2018 | Change (pct points) |
|---|---|---|---|---|---|
| 1. Late: seller handover late | 172 | 978 | 0.84% | 1.77% | +0.94 |
| 2. Late: seller on time (carrier or promise) | 432 | 3,732 | 2.10% | 6.76% | +4.66 |
| 3. On time despite late handover | 1,046 | 2,122 | 5.08% | 3.84% | -1.24 |
| 4. On time, handover on time | 18,946 | 48,382 | 91.99% | 87.63% | -4.36 |

Among late orders only (causes 1 and 2):

| Cause | Share of late orders 2017 | Share of late orders 2018 | Average days late 2017 | Average days late 2018 |
|---|---|---|---|---|
| 1. Late: seller handover late | 28.5% | 20.8% | 7.31 | 10.09 |
| 2. Late: seller on time (carrier or promise) | 71.5% | 79.2% | 10.50 | 10.72 |

**Carrier window versus actual transit, by destination state.** *Allowed window* = estimated delivery date minus shipping limit date; *transit* = carrier handover to delivery; *cushion* = median allowed window minus median transit. Only orders where the seller handed over on time are used, to isolate the carrier stage. States need at least 30 orders in each year.

**National row:** 19,378 orders (2017) and 52,114 (2018), about 94% of delivered orders in the window.

| | Jan to Aug 2017 | Jan to Aug 2018 |
|---|---|---|
| Median allowed window | 18 days | 17 days |
| Median transit | 7 days | 7 days |
| Median cushion | about 11 days | about 10 days |
| Share of orders whose transit exceeded the allowed window | 4.70% | 12.18% |

**State results (allowed window days, median transit days, share over window; 2017 to 2018):**

| State | Allowed window | Median transit | Share over window |
|---|---|---|---|
| MA | 28 to 22 | 15 to 17 | 4.5% to 27.2% |
| CE | 29 to 25 | 14 to 16 | 6.8% to 25.9% |
| PA | 29 to 31 | 14 to 20 | 4.8% to 22.5% |
| BA | 26 to 22 | 14 to 14 | 7.2% to 21.9% |
| MS | 20 to 20 | 11 to 11 | 3.8% to 20.3% |
| RJ | 18 to 21 | 7 to 9 | 5.0% to 19.8% |
| ES | 20 to 19 | 8 to 11 | 4.6% to 18.3% |
| PE | 28 to 23 | 13 to 12 | 5.4% to 14.4% |
| RS | 20 to 22 | 8 to 10 | 2.4% to 12.4% |
| MG | 18 to 18 | 7 to 7 | 2.1% to 9.1% |
| SP | 14 to 12 | 5 to 4 | 4.7% to 8.9% |
| PR | 18 to 18 | 7 to 7 | 3.1% to 7.8% |

PI and SE also show large rises (PI 3.0% to 21.7%; SE 7.3% to 20.3%) but rest on thin 2017 bases (under about 100 orders) and are omitted from the table above. Largest losses of cushion: PI (-8.5 days), MA (-8), CE (-6), ES, BA, PA and PE (-4 each).

**Findings:**

- **Most of the rise is in orders where the seller handed over on time.** Cause 2 accounts for 4.66 of the 5.60 point rise in the late rate (about 83%), and its share of late orders went from 71.5% to 79.2%. Cause 2 orders grew about 8.6 times against about 5.7 times for cause 1. Cause 2 mixes carrier slowness and over-tight promises, so this points at the carrier stage and the promise, not at which of the two.
- **Sellers did not hand over late more often; late handovers turned into late deliveries more often.** Orders with a late handover (causes 1 and 3) were about 5.9% of delivered orders in 2017 (1,218) and 5.6% in 2018 (3,100). The share of those that arrived late rose from about 14% to about 32%, which is why cause 3 shrank by 1.24 points while cause 1 grew. This fits a thinner delivery buffer. It is co-occurrence, not proof.
- **Severity moved only for seller-late orders.** Average days late for cause 1 rose from 7.31 to 10.09, while cause 2 stayed near 10.5 to 10.7. In 2017 seller-on-time late orders were clearly the more severe group (10.50 against 7.31 days); by 2018 the gap had largely closed.
- **The rise is in the tail, not the typical order.** Medians barely moved nationally, but the share of orders overrunning the carrier window rose from 4.7% to 12.2% (about 2.6 times, with a sampling interval of only about 0.3 points either way).
- **It happens even when the seller handed over on time.** The 19,378 and 52,114 orders in the national row are exactly causes 2 and 4 combined. Among them, the late rate (delivered after the estimate) rose from about 2.2% to about 7.2%, below the 4.7% to 12.2% share over window, which is consistent with share over window being an upper bound. The rise in lateness is therefore not only a seller-handover story: the carrier stage (or the promise for it) contributes substantially.
- **The share over window rose in 23 of the 25 states shown.** It fell only in AL (32.6% to 26.3%, from a thin base of 92 orders) and AM (5.1% to 3.8%).
- **Two mechanisms appear.** (1) Several north-eastern states lost cushion mainly because the **allowed window was shortened** in 2018 (PI, MA, CE, PE, SE, BA, RN), sometimes alongside slower transit; PA and ES are more clearly slower transit. (2) Large southern and south-eastern states (RJ, MG, RS, PR, SP, MS) kept roughly the **same median cushion yet saw the share over window rise**, which points to a reliability problem in the tail that medians cannot show.
- **Revised reading.** An earlier tentative view was that delivery slowed and promises did not tighten. At the national median that still holds (allowed window 18 to 17), but by state the allowed window shrank in several north-eastern states. The accurate reading is: *nationally the typical order is unchanged and the tail got heavier; regionally, some states had tighter windows and some had slower transit.*
- Remote northern states (AM, AC, RO) had longer windows in 2018 but on 30 to 110 orders per year, so are treated as directional only.

### 4.4 What lateness does to reviews

Delivered orders, January 2017 to August 2018, latest review per order. Bin boundaries are my choice; nothing special happens at those days.

| Delay bin | Reviews | 1-star share | 5-star share | Average score | 1 to 2 stars |
|---|---|---|---|---|---|
| Early 8+ days | 70,673 | 6.5% | 63.7% | 4.32 | 9.0% |
| Early 1 to 7 days | 17,229 | 7.1% | 57.5% | 4.20 | 10.2% |
| On the estimated date | 1,280 | 8.5% | 50.6% | 4.03 | 12.4% |
| Late 1 to 3 days | 1,851 | 25.1% | 33.2% | 3.29 | 32.1% |
| Late 4 to 7 days | 1,738 | 58.5% | 14.2% | 2.11 | 67.6% |
| Late 8 to 14 days | 1,430 | 70.9% | 6.8% | 1.66 | 80.3% |
| Late 15 to 30 days | 990 | 70.8% | 5.1% | 1.62 | 81.8% |
| Late over 30 days | 311 | 64.3% | 13.2% | 2.03 | 68.5% |
| **All orders** | **95,502** | **9.7%** | **59.3%** | **4.16** | **12.8%** |

**Findings:**

- **A threshold, not a slope.** The 1-star share is 6.5% to 8.5% for early or on-time orders, 25.1% at 1 to 3 days late (about three times the on-the-date level) and 58.5% at 4 to 7 days late.
- **The damage saturates after about a week.** The 8 to 14 and 15 to 30 day bins are almost identical (70.9% and 70.8%). Crossing the threshold matters more than how far past it an order goes.
- **Earliness is rewarded:** the highest 5-star share (63.7%) and lowest 1-star share (6.5%) are for orders 8 or more days early, against 50.6% and 8.5% on the estimated date.
- **Late orders are a small share of reviews but a large share of bad ones.** Late orders: 6,320 reviews (6.6%) and 3,397 one-star reviews, **36.6% of all 1-star reviews**. Orders 4 or more days late: 4,469 reviews (4.7%) and 2,932 one-star reviews (31.6%). About 71% of reviewed late orders were 4 or more days late.
- **Lateness is a major but partial driver.** Orders on time or early account for 5,884 one-star reviews, **63.4%** of the total, so removing lateness would not remove most bad reviews. Other causes (product, seller and so on) were not examined.
- The over-30-days bin rebounds slightly (64.3% 1-star) on only 311 reviews. The reason is not established and nothing is read into it.

### 4.5 Repeat business

> **Provisional.** The figures in this section come from a rerun with the data end date set to 2018-08-29. An earlier run gave materially different figures (about 1,900 repeaters and a 4.1% repeat rate) that could not be reproduced. The reconciliation steps are listed under [Further analysis](#12-further-analysis). Do not quote the exact numbers until that is closed.

- **Method:** customers are identified by the unique customer identifier. Each customer's first order is kept if it was delivered between January 2017 and the point where a full 180-day follow-up still fits before the data end date (first deliveries to about early March 2018). A repeater placed another non-canceled, non-unavailable order after the first delivery and within 180 days. The fixed window gives every customer equal time to return.
- **Overall repeat purchasing is very rare:** about 1.8% within 180 days (952 repeaters among 51,915 eligible customers).
- **Customers whose first order arrived late returned about a quarter less often** (about 1.4% against 1.9%), a gap of about **0.5 percentage points** with an approximate 95% interval of 0.04 to 0.95 points. This is **only borderline significant**. Within the late bins there is no clean dose-response (1.45%, 1.36%, 1.11% on 22, 8 and 6 repeaters).
- **Review score explains little of the gap.** Repeat rate by first-order score runs from 1.31% (2 stars) to 1.94% (5 stars); customers who left 1 or 2 stars returned at about 1.5% against about 1.9% for 3 to 5 stars, which is borderline.
- **Direct retention loss is small.** If the whole 0.5-point gap were caused by lateness, it would be about 13 fewer repeat customers among the 2,643 late customers in this cohort.
- **Decision:** this is reported as a **tested hypothesis with a small, fragile effect**, not as the basis of the business case. The stronger case rests on review damage and delivery reliability.
- Design choices: customers whose first order was canceled or unavailable are excluded; second orders placed before the first delivery do not count; repeats are counted per customer, not per order.
- **Effect on the impact model:** only 36 repeat customers sit among 2,643 late first-order customers, too few to support a monetised retention effect, so the impact model has **no retention channel** (see [section 6](#6-what-it-is-worth)).

---

## 5. Metric definitions

- **Delay** = `DATEDIFF(day, estimated delivery date, actual delivery date)`. Day granularity on purpose: the estimate carries no time of day, so delivery on the estimated date counts as on time.
- **Late order** = delay greater than 0. **Late rate** = late orders divided by all delivered orders.
- **Average delay** = average days late **among late orders only** (`CASE WHEN delay > 0`, no `ELSE`). "Among late orders" is always stated next to the number.
- **Average days late per delivered order** (mean tardiness) = late rate × average delay among late orders = total late days divided by delivered orders. This is the project's "late score", presented under its plain name.
- **Median and 90th percentile delay** are reported alongside the mean because 100+ day outliers skew it.
- **Lift** = share of late orders divided by share of orders. **Severity ratio** = entity average delay when late divided by overall average delay when late. Late score ratio = lift × severity ratio.
- **Share over window** (carrier stage) = share of orders whose transit exceeded the allowed window. It is stricter than "late": an order shipped early can overrun the window and still arrive before the estimate, so it is an **upper bound** on the late rate among those orders.
- **Exposure** = revenue (item price, freight excluded, in R$) on late orders. It is measured and is **not a loss**: late orders were delivered and paid for. **Excess late revenue** = late revenue in an entity above what the overall late rate predicts. **Pool** = excess late revenue in flagged entities, put on an annual footing. **Avoidable share** = the fraction of a pool a fix removes (an assumption). **Break-even avoidable share** = the share of a pool a fix must remove to cover its cost; above 100% means it cannot pay for itself even if it removed the whole pool. All revenue is seller sales (GMV), not Olist's own revenue.
- **Window and scope:** delivered orders only, January 2017 to August 2018; January to August in both years for like-for-like comparisons; 95% Wilson intervals; a **30-order minimum** per entity; the order-and-entity pair counting rule for sellers and categories.
- **Grain:** per order. About 1% of orders have multiple sellers. **[TO FILL: state the final rule for seller-level numbers; the log still records this as open.]**
- Every chart and dashboard page carries a definitions footnote stating whether it covers all delivered orders or late orders only.

---

## 6. What it is worth

The Excel impact model (documented in the companion guide, *Olist Delivery Impact Model: Model Guide and Calibration Manual*) separates three things: **exposure** (measured), **pool** (measured: the excess concentrated in flagged entities) and **benefit** (assumed). It estimates how much revenue is exposed to late delivery, where it is concentrated, how much a fix could plausibly avoid, and what would have to be true for a fix to pay for itself.

**Conventions.** Currency is R$. "Revenue" means item price on delivered orders, freight excluded, so it is seller sales (GMV), not Olist's own revenue. Annual figures are run-rates: January to August 2018 multiplied by 12/8 (1.5). **Exposure is not loss:** late orders were delivered and paid for. Money is recovered only through the benefit channels below, and all of those are assumptions.

**What the model does not do.** It has **no retention channel**: only 36 repeat customers sit among 2,643 late first-order customers, too few to support a monetised retention effect. Review damage (about 2,860 to 2,980 excess 1-star reviews, an upper bound) is reported as a KPI and is **not converted into currency**. The dataset holds no cost, margin, refund, support or commission data, so every benefit and cost input is an assumption.

### 6.1 Measured exposure (like-for-like, January to August)

| | 2017 | 2018 |
|---|---|---|
| Delivered orders | 20,596 | 55,214 |
| Late orders | 604 | 4,710 |
| Revenue | R$2.78M | R$7.56M |
| Late revenue | R$106,569 | R$703,568 |
| Late revenue share | 3.84% | 9.31% |
| Revenue per late order | R$176.44 | R$149.38 |
| Revenue per on-time order | R$133.65 | R$135.67 |
| Late freight | R$15,109 | R$120,386 |

- Late orders are worth about 10% more than on-time orders in 2018 (R$149 against R$136). R$149.38 is the conversion factor used throughout to turn revenue into orders.
- Annualised 2018 late revenue is about **R$1.055M**.
- **Ceiling.** At the 2017 late-revenue share, 2018 late revenue would have been about R$289.8K, so the *excess* is about **R$413.8K, or about 59%** of 2018 late revenue. This is the most that returning to the 2017 level could remove. It rests on only 604 late orders in 2017, so treat it as an upper bound and not as a recommendation.

### 6.2 Where the excess sits (January 2017 to August 2018)

The entity files cover 27 states and the top 25 sellers by late revenue. The state file adds up to 96,144 orders, 6,472 late orders and R$973,874 of late revenue, which ties exactly to the all-years row of the time table (the model's first integrity check). Flags here are for the full window, not the 2017-only flags used in the persistence test.

| | Flagged states | Flagged top-25 sellers |
|---|---|---|
| Flagged entities | 15 | 12 |
| Late revenue in flagged entities | about R$519K | about R$144K |
| Share of all late revenue | 53.3% | 14.7% |
| Share of all revenue | 33.0% | not applicable |
| Excess late revenue | about R$197.1K | about R$43.3K (lower bound) |
| Excess as a share of all late revenue | 20.2% | 4.4% |
| **Pool, annualised** | **about R$213.6K** | **about R$46.9K** |

- The 15 flagged states hold about **33% of revenue but 53% of late revenue**.
- The seller pool is a **lower bound** (top 25 only). Two sellers in that file have fewer than 30 orders (14 and 1), are correctly not flagged, and must stay out of any seller target.
- The pools apply the entity files' shares to the 2018 run-rate, which assumes the geographic and seller mix of lateness still holds.

### 6.3 Levers

Pools are disjoint. Plans A and B are **alternatives** (two views of the same late orders) and are never added together.

| ID | Lever | Annual pool | Owner | Success measure |
|---|---|---|---|---|
| A1 | Promise recalibration in north-eastern states (BA, CE, PE, MA, PI, SE, RN) | about R$80.7K | Delivery estimate team | Late rate in A1 states |
| A2 | Carrier reliability in RJ, PA, ES and MS | about R$116.0K | Logistics and carrier management | Late rate, or share over the carrier window, in A2 states |
| B | Seller programme for flagged top-25 sellers | about R$46.9K | Seller management | Late rate of flagged sellers |
| C | Ceiling: return to the 2017 level | about R$620.7K (derived: excess R$413.8K x 1.5) | Not applicable | Not funded |

Flagged states without a clear mechanism (SC, AL, PB, TO) are labelled "Other" and receive no lever. A1, A2 and Other together equal the full flagged excess.

### 6.4 Assumptions (placeholders)

**None of these can be derived from the data.** They are placeholders, and the Low-to-High spread reflects ignorance, not a measured confidence interval. Low is the pessimistic case in every row.

| Input | Unit | Low | Base | High |
|---|---|---|---|---|
| Avoidable share, A1 (promise recalibration) | share of pool | 20% | 40% | 60% |
| Avoidable share, A2 (carrier reliability) | share of pool | 15% | 30% | 45% |
| Avoidable share, B (seller programme) | share of pool | 10% | 20% | 30% |
| Fix cost, A1 (non-conversion) | R$ a year | 8,000 | 4,000 | 2,000 |
| Fix cost, A2 | R$ a year | 40,000 | 20,000 | 10,000 |
| Fix cost, B | R$ a year | 12,000 | 6,000 | 3,000 |
| Conversion loss, A1 (longer estimates cost some sales) | share of A1 revenue (about R$1.12M a year) | 1.0% | 0.5% | 0.2% |
| Refund or compensation rate | share of order value | 0% | 5% | 10% |
| Support cost | R$ per late order | 3 | 6 | 12 |
| Take rate (optional, only for an Olist-revenue view) | share of GMV | 10% | 15% | 20% |

- **Benefit per avoided late order** = refund rate x revenue per late order + support cost: R$3.00 (Low), R$13.47 (Base), R$26.94 (High), or 2.0%, 9.0% and 18.0% of a late order's value.
- **Why these values.** The avoidable shares are ranked by evidence: A1 is highest because estimates are within Olist's control and the allowed window was shortened in 2018 (for example PI and MA from 28 to 22 days); A2 is lower because the rise in the tail of RJ-type states is a reliability problem, harder to change than a promise; B is lowest because seller persistence was modest. Fix costs are sized to be comparable with the pools, because a cost far larger than the pool makes every result negative by construction. The conversion loss is the least certain input in the model. The Low refund rate is 0% on purpose.
- **Stress case:** refund rate and support cost set to 0, shares and costs at Base, so only measured exposure remains and net benefit equals minus the cost.

### 6.5 Results (with the assumed inputs above)

| Scenario | A1 net | A2 net | Plan A net | Plan B net |
|---|---|---|---|---|
| Low | -R$18.9K | -R$39.7K | -R$58.5K | -R$11.9K |
| **Base** | **-R$6.7K** | **-R$16.9K** | **-R$23.5K** | **-R$5.2K** |
| High | +R$4.5K | -R$0.6K | +R$3.9K | -R$0.5K |
| Stress (no refund or support benefit) | -R$9.6K | -R$20.0K | -R$29.6K | -R$6.0K |

**Base break-even avoidable shares:** A1 about 132%, A2 about 191%, B about 142%.

**How to read this.**
- A break-even share above 100% means a lever cannot pay for itself even if it removed the whole pool. That is a legitimate result and a finding, not an error.
- With these placeholders, no lever pays for itself in the Base case. The benefit per avoided order (about R$13.47) is small against fixed costs. Only the High scenario turns positive, and only for A1 (+R$4.5K).
- It tells you what would have to be true: a higher refund or compensation rate, much lower costs, or a benefit channel the data cannot measure (for example new-customer conversion from better ratings, seller churn, or support load beyond the assumed R$3 to R$12).
- The case for acting on delivery reliability therefore rests on the service-level evidence (the review cliff and the persistent regional pattern), not on refund and support savings. The way to firm up the numbers is a pilot: fix two states and compare them with two similar control states (see [Further analysis](#12-further-analysis)).

---

## 7. Recommendations

Ranked by how well the evidence supports them. Pools, Base net benefit and break-even shares come from the impact model's **assumed** inputs ([section 6.4](#64-assumptions-placeholders)); none of them pays back on refund and support savings alone, so **start with a pilot** (fix two states and compare them with two similar control states) before committing a full programme.

| # | Recommendation | Evidence | Annual pool and Base result | Success measure |
|---|---|---|---|---|
| 1 | **Recalibrate promise windows in the north-eastern states (A1: BA, CE, PE, MA, PI, SE, RN).** First audit whether the estimate or the shipping limit changed, and whether the shorter window is realistic. Watch for lost sales if estimates are lengthened. | Allowed window fell 4 to 6 days in these states (for example PI and MA from 28 to 22); states flagged in 2017 ran 15.1% late in 2018 against 6.1% | Pool about R$80.7K; Base net -R$6.7K; break-even 132% | Late rate in A1 states; median cushion |
| 2 | **Improve carrier reliability in RJ, PA, ES and MS (A2).** | Median cushion unchanged in RJ and MS, yet share over window rose (RJ 5.0% to 19.8%, MS 3.8% to 20.3%); PA and ES transit slowed (14 to 20 and 8 to 11 days) | Pool about R$116.0K; Base net -R$16.9K; break-even 191% | Late rate, or share over the carrier window, in A2 states |
| 3 | **Run a seller programme (scorecards, coaching) on a rolling flag, not a fixed named list (B).** Lower priority. | Seller persistence is modest (lift 1.25) and the worst-10 list is unstable | Pool about R$46.9K (lower bound); Base net -R$5.2K; break-even 142% | Late rate of flagged sellers; on-time handover rate |
| 4 | **Manage to the threshold:** track the share of orders 4 or more days late, not average delay. Not modelled in currency. | 1-star share jumps from 25% to 58% between 1 to 3 and 4 to 7 days late, then plateaus; about 2,860 to 2,980 excess 1-star reviews (upper bound) | Review damage reported as a KPI only | Share of orders 4+ days late; 1-star share |

Plans A and B are alternatives, not additive. Flagged states with no clear mechanism (SC, AL, PB, TO) receive no lever.

---

## 8. Decision log

- **2016 excluded:** 272 orders, too thin for comparison.
- **Canceled orders dropped as too few.** The count is to be reported; the dataset does not say whether they were customer-initiated, so no assumption is made. **[TO FILL: count by status.]**
- **City-level analysis dropped:** most cities have single-digit orders and a few have 100+ day outliers. Moved to state level.
- **Pin-code level skipped:** no reliable way to interpret Brazilian postal prefixes here.
- **Seller-level handover delay ratio dropped** (shipping delay divided by delivery delay): unstable for small sellers and hard to interpret. Replaced by an order-level cause breakdown.
- **Trend charts restricted to January 2017 to August 2018** (end-of-data artifact and thin 2016).
- **Like-for-like comparison** (January to August both years) used for headline figures instead of full-year comparisons.
- **Percentile and Wilson-interval reporting** in place of unqualified "significant".
- **The 121 outliers kept** (no date errors).
- **September 2017 shown with and without, no recommendation based on it.**
- **Late score renamed** "average days late per delivered order".
- **Retention reported as a small, fragile effect** and not made the centre of the business case. The impact model has no retention channel.
- **Review damage reported as a KPI, not converted into currency** (about 2,860 to 2,980 excess 1-star reviews, an upper bound).
- **Exposure is never called a loss.** Money is recovered only through assumed benefit channels.
- **Plans A and B are alternatives**, two views of the same late orders, and are never added together. Lever pools are disjoint.
- **Low is the pessimistic case in every row** (small benefit, large cost, so cost rows run from large to small). Base is the best single guess, not the midpoint.
- **Break-even avoidable share is reported before any prediction**, because it needs no guess about how well a fix works.
- **Seller sales (GMV) used, not Olist's own revenue**; a take rate is optional and unsourced.
- **Shares, not rupees, from the entity files.** They cover 20 months, so their shares are applied to the 2018 run-rate.
- **Placeholder assumptions kept as placeholders.** They were not adjusted to force positive results.

---

## 9. Dead ends and what surprised me

- **The 72% Pareto that mirrored volume.** The top 10% of sellers by number of delays accounted for 72% of delays but 61% of deliveries (lift about 1.18). Ranking by the outcome selects on the outcome, so it was redone by volume. The honest reframing is that a manageable list of high-volume sellers covers most of the exposure.
- **"Doubling" became "tripling".** The full-year comparison understated the change once the like-for-like months were used.
- **The flat yearly average delay** that contradicted rising monthly figures turned out to be one month (September 2017, 33 backlog orders).
- **Shipping-delay ratio distribution** and **city-level scores** swamped by tiny samples.
- **A suspicious 100% late rate in late 2018** was an artifact of the data cutoff, not a real collapse.
- **Surprise:** lateness is a tail problem. The average buffer is 10 to 13 days, yet the late rate tripled.
- **Surprise:** reviews do not degrade gradually; they fall off a cliff at about 3 days late and then plateau.
- **Surprise:** category differences in lateness do not carry over from one period to the next.
- **Surprise:** the money is modest next to the exposure. Late orders are worth about 10% more than on-time orders, yet the benefit of avoiding one (refund and support savings) is only about R$13 in the Base case, so on those channels alone the fixes do not pay back.

---

## 10. Assumptions and limitations

**General**

- Data covers roughly 2016 to 2018; 2016 is sparse, and behaviour may have changed since.
- Some orders have missing dates and geolocation data is noisy.
- No cost, margin, CAC or support-cost data: all financial figures rest on stated assumptions with low, base and high scenarios.
- Late delivery and bad reviews are linked, but distance, category, seller quality, season and price also drive both. The analysis shows association, not cause.

**By analysis**

- **Rates and trends.** Grouped by delivery month, so a problem can land in a later month than it began. Day-level comparison: a handover on the shipping limit date counts as on time.
- **Survivorship.** Orders never delivered, stuck in shipped, or canceled after the estimate passed are invisible in delivery metrics. **[TO FILL: counts.]**
- **Concentration.** Lift is relative and descriptive; a modest lift on a large entity can hold more late orders than a big lift on a small one. Entities overlap (a category may look late because of the states or sellers it passes through), and this analysis does not separate them. The 30-order minimum drops small entities. Statistical flags are signals, not diagnoses; with about 3,000 sellers, roughly 2.5% fall above the 95% line by chance alone.
- **Persistence.** Period 1 (2017) is noisier than period 2 and the periods differ in length and season. Flags are relative to each period's own overall rate, which roughly doubled. Eligibility needs at least 30 orders in both periods, so only 187 sellers (about half of 2018 orders) qualify and the seller result describes established sellers only. Regression to the mean explains some drop-off. Orders from the same seller or state are correlated, which may make comparisons look more certain than they are. Persistent does not mean caused by the entity.
- **Cause breakdown.** Cause 1 (late handover) is co-occurrence, not proof. Cause 2 mixes carrier slowness and over-tight promises. Multi-seller orders are measured against the latest shipping limit, which is slightly lenient to sellers.
- **Carrier window.** The allowed window is a proxy for the carrier share of the promise, not a documented definition. Restricting to on-time handovers isolates the carrier stage but selects a subset (about 94% of orders). Destination state only; origin is ignored. Medians hide the tail. State-level changes have no confidence intervals yet, and several states have thin 2017 bases (PI, SE, RN, TO, RO, AM, AC, AL, PB).
- **Reviews.** Voluntary and self-selected. Only delivered orders are included, so the worst failures are missing. Whole-day delay and my own bin boundaries; the latest review is kept when an order has more than one. No state or category controls. A star rating measures how someone felt about one order, not what they will do next.
- **Repeat business.** Association only; late deliveries cluster in remote states, which may have lower repeat purchasing for other reasons. Very few customers buy twice, so retention analysis is weak, and the unique customer identifier is imperfect, so true repeat rates are probably understated. Review score is used as the main experience measure for that reason.

**Impact model**

- The 12/8 annualisation assumes the rest of the year looks like January to August. Seasonality (for example a November peak) is not modelled.
- State and seller shares come from a 20-month window and are applied to the 2018 run-rate, which assumes the mix has not shifted.
- Excess is measured against the window's overall late rate, not the 2018 rate. Because lateness rose sharply in 2018, this affects how large the pool looks.
- One revenue per late order (R$149.38) is used for all levers, although it differs by region.
- The seller file covers only the top 25 sellers by late revenue, so the seller pool is a lower bound.
- The ceiling (return to the 2017 level) rests on only 604 late orders in 2017.
- Seller and state flags are statistical signals, not diagnoses. Persistence was strong for states, modest for sellers and absent for categories.
- The benefit channels, avoidable shares, costs and conversion loss are all assumptions, and their Low-to-High spread reflects judgement, not a confidence interval.
- Association, not cause: nothing in the model proves that a fix would remove the excess.

---

## 11. Deliverables

- **Power BI dashboard (3 pages):** (1) what happened, late rate and the like-for-like comparison; (2) where, regional carrier window and persistence; (3) impact, the review cliff. Every page carries a definitions footnote. 

- **Excel impact model (done):** sheets are README (scope, window, definitions, limitations), Data (four raw CSV tables: `tblTime`, `tblStates`, `tblSellers`, `tblSplit`), Assumptions (scenario selector, 1 for Low, 2 for Base, 3 for High, and all inputs), Baseline (measured exposure, ceiling, run-rate, entity pools), Levers (one row per lever: pool, avoided revenue, cost, net benefit, break-even), Scenarios (Low, Base, High, Selected and Stress side by side, with a chart), Checks (TRUE or FALSE integrity tests with a master warning cell) and Assumption_log (reasoning, source and change history for every input). Blue font marks typed inputs, black formulas and green cross-sheet links. It is documented in the companion *Model Guide and Calibration Manual*. 

- **Model integrity checks:** state totals tie to the time table (96,144 orders, 6,472 late orders, R$973,874 late revenue); A1, A2 and Other equal the flagged pool; the Selected column matches the Levers sheet; avoidable shares lie between 0 and 1; Low is no better than Base, and Base no better than High; average order values agree with the retention cohort table (R$150.79 late and R$136.43 on time, against R$150.47 and R$135.99).
- **One-page memo:** 


---

## 12. Further analysis

Listed in the order I would tackle them. Items 1 to 4 most affect what the README can claim.


1. **Replace the placeholder assumptions with sourced values**, in order of influence. First run a one-at-a-time sensitivity (a tornado chart on Plan A net benefit) to find the top three inputs, then calibrate: refund rate from company data or a published analogue (keep 0% as Low), support cost as contacts per late order times cost per contact, fix costs bottom-up (people, tooling, carrier fees, one-off set-up over its useful life), and the take rate from the seller agreement.
2. **Measure the avoidable share with a pilot.** Fix two states and compare their late rate with two similar control states, then use the observed reduction as the Base value. Triangulate with history (how much of the 2017 to 2018 gap a reversal could explain) and with persistence (the weaker the persistence, the lower the share).
3. **Measure the conversion loss from longer estimates** with an A/B test; without one, keep the range wide.
4. **Exclusion and coverage counts.** Delivered orders with complete dates, orders excluded by status, orders excluded for missing item rows or carrier dates, and review coverage.
5. **Outlier sensitivity check.** Rerun average delay, the share more than 30 days late and the 90th percentile with and without the 121 outliers.
6. **Resolve the seller grain rule** for multi-seller orders.
7. **Confidence intervals** on state-level share over window and on cushion changes.

**Questions the current analysis cannot yet answer**

8. **Separate carrier from promise** for ordinary late orders: the carrier-window comparison with all orders (handover filter off), and a check, for the states where the window shrank (the A1 states), of whether the estimate or the shipping limit changed.
9. **Separate geography from seller and category.** A logistic regression of late delivery with state, seller and category as controls, and a check of whether the high-lift states are the ones that lost cushion.
10. **Stratify the review cliff** by state and category, or run a regression with those as controls, to see whether the threshold holds within regions.
11. **Check review timing** for the over-30-days bin: were very late orders reviewed before they were finally delivered?
12. **Repeat business within states.** If the late-versus-on-time gap disappears within states, the retention story largely goes away. A 90-day follow-up window would include later cohorts at the cost of fewer repeaters.
13. **Rerun the remaining persistence outputs** once understood (coverage, flag transitions, rank correlation, named lists), and test persistence on half-year windows.

**Possible extensions**

14. **Extend the impact model:** add a freight-refund channel (annualised late freight is about R$180.6K, from R$120.4K for January to August 2018) as a separate benefit row with its own input; add a what-if data table (avoidable share against refund rate, output Plan A net benefit); set the annualisation factor from a prior year's ratio if seasonality matters; treat product categories as another plan, never added to A or B; and, if a review or retention channel is ever added, put it behind a switch that is off by default and label it as unsupported by the data.
17. **Origin-destination route analysis** using seller state, and distance from the geolocation table once its noise is cleaned.
18. **A predictive model of late-delivery risk at order time** (destination, seller, category, promise length, price) to support promise-setting, evaluated out of time.
19. **Promise-calibration simulation:** what late rate and review profile would result from lengthening estimates for high-risk orders, and the trade-off with conversion.
20. **Unquantified cost channels** if data becomes available: seller churn, support load, and the effect of ratings on new-customer conversion.
21. **Dashboard upgrade:** replace any hand-typed tables with direct SQL connections, add a date table and a state slicer.

---

## 13. How to reproduce

**Data:** the public Olist Brazilian e-commerce dataset (orders, order items, customers, products, sellers, reviews, category translations), loaded into a SQL Server database named `olist`. **[TO FILL: link and load method.]**

**Tools:** SQL Server for all calculations, Power BI for the dashboard, Excel for the impact model. **[TO FILL: state whether Python was used; the log records local pandas as blocked by a security setting, with an export-to-CSV and Colab route as the fallback.]**

**Suggested repository layout** (adjust names to match your files):

## Project Structure

```text
olist_analysis/
├── .venv/
├── dashboard/
│   └── olist_overview.pbix
├── data/
│   ├── late_revenue_breakdown_over_time.csv
│   ├── late_revenue_over_sellers_top25.csv
│   ├── late_revenue_over_states.csv
│   ├── like_to_like_comparison.csv
│   ├── month_data.csv
│   ├── revenue_split_lateVSontime.csv
│   ├── REVIEW.csv
│   └── State.csv
├── docs/
│   ├── Olist Delivery Impact Model Model Guide ...pdf
│   ├── Olist README Flags (running list).docx
│   ├── One-Page Memo Olist Late Delivery Analy...pdf
│   ├── original request.txt
│   └── README_1.md
├── excel/
├── notebooks/
└── sql/
    ├── misc_scripts/
    ├── 00_overview_and_general_trend.sql
    ├── 01_like_for_like.sql
    ├── 02_monthly_analysis.sql
    ├── 03_outlier_analysis.sql
    ├── 04_sept_2017.sql
    ├── 05_concentration.sql
    ├── 06_cause_and_carrier_window.sql
    ├── 07_persistance_of_worst_entities.sql
    ├── 08_promise_Analysis_over_states.sql
    ├── 09_review_by_delay_bin.sql
    └── 10_repeat_business.sql
```

**Run order:** load and check data, then monthly trend, like-for-like, outliers, concentration, cause and carrier window, reviews, persistence, repeat business. Parameters to state for the repeat-business query: 180-day follow-up, data end date 2018-08-29 (set by hand), first deliveries from 1 January 2017.

**Rebuilding the impact model.** Run the four SQL outputs (`late_revenue_breakdown_over_time`, `late_revenue_over_states`, `late_revenue_over_sellers_top25`, `revenue_split_lateVSontime`) and paste each once into the Data sheet as an Excel Table (`tblTime`, `tblStates`, `tblSellers`, `tblSplit`). Never edit the values. Use only the "Jan-Aug only" rows of `tblTime`, because the other scope contains full-year 2017. Add a `mechanism` column (A1, A2 or Other) to `tblStates` next to `flag`. All assumptions are typed once on the Assumptions sheet and read everywhere else by name; the scenario selector is `Assumptions!B1`. After any change, confirm the master check on the Checks sheet is clear and that the Selected column matches the Levers sheet. To refresh with new data, rerun the queries, paste over the old tables inside their Excel Tables, and update the window in the README and the Assumption_log.
