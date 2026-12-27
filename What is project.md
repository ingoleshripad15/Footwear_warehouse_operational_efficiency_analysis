We build a system that analyzes the complete operational process and tells management where time, money, and resources are being wasted.



##### **ChatGPT - 3,4,5 are main Chats of this project**



**Company ka kaam kaise chal raha hai, kaha delay ho raha hai, kaunse department ki wajah se problem aa rahi hai, aur process ko fast aur efficient kaise bana sakte hain — ye system batayega.**



The final solution could contain:

1\. Executive Overview: Overall operational performance.

2\. Process Analysis: Processing time, waiting time, and bottlenecks.

3\. Department Analysis: Which departments are performing well or poorly.

4\. SLA Analysis: Breaches, compliance, and pending cases.

5\. ML Risk Analysis: Applications or cases likely to be delayed.



**In one sentence: This project tells a company how efficiently its internal processes are working, where delays occur, why they occur, and how to prevent them.**

##### Dataset using :**Footwear WarehouseExpected**



**Main business question:**



**Which warehouse operations consume the most time and resources, what factors reduce productivity, what is their estimated cost impact, and what improvements can increase operational efficiency?**



**By the end, we should have:**

**1. Business Requirements Document.**

**2. Dataset evaluation and data dictionary.**

**3. System architecture and ER diagram.**

**4. Relational database.**

**5. Advanced SQL analytical layer.**

**6. Python ETL pipeline.**

**7. EDA and statistical analysis.**

**8. Operational KPI framework.**

**9. Process bottleneck analysis.**

**10. Root-cause investigation and recommendations.**

**11. Trained and evaluated ML model.**

**12. Power BI management reporting solution.**

**13. Testing and validation documentation.**

**14. Complete GitHub repository.**

**15. Interview and placement preparation material.**



**Dataset: India Government e-Procurement Tenders \& Award-of-Contract (2026)**

**UK Find a Tender Service – Open Contracting Data Standard**



**HMDA Loan/Application Register (2020–2025**



**Mendeley E-Commerce Dataset (published 2020)**



**How this will support the actual project**

**The dataset is specifically designed to answer these four questions:**

1\. Current-state analysis



What is the average processing time, waiting time, application volume, completion rate and cost?



2\. Bottleneck identification



Which stage or department has the longest queue, highest workload, largest processing delay and most rework?



3\. Cost quantification



Which activities consume the most employee time and labour cost? How much is attributable to repeated work?



4\. Improvement recommendation



What happens if we reduce the bottleneck's queue time, processing time or rework rate by 10%, 15% or 20%?





**Core analysis**

**1. Current-state process performance**

**2. Bottleneck and waiting-time identification**

**3. Resource and workload analysis**

**4. Cost estimation and impact analysis**

**5. Improvement recommendations and what-if scenarios**





**Example business questions**

1\. Which picking waves take the longest to complete?

2\. How does the number of items affect picking duration?

3\. Which operators handle the highest workload?

4\. Which warehouse locations contribute most to travel distance?

5\. How does order complexity affect picking productivity?

6\. Which storage strategy produces more efficient picking routes?

7\. How can the same warehouse fulfil more orders with the same workforce?

8\. What would happen to labour costs if picking time were reduced by 10% or 15%?



**Our project will answer four business questions:**

**1. Current state: How efficiently is the warehouse currently operating?**

**2. Bottlenecks: Which picking operations, orders, locations or storage arrangements create inefficiency?**

**3. Cost impact: How much labour time and estimated money are consumed?**

**4. Improvement: What changes could reduce picking time and estimated costs by 5%, 10% or 15%?**





**Analysis area	Metrics and business questions**

Picking productivity	Quantity picked per wave, picking time, units per hour

Operator performance	Workload distribution, average wave duration, productivity

Order complexity	Relationship between quantity, product variety and picking time

Storage efficiency	Product distribution and storage-location accessibility

Routing efficiency	Distance travelled and possible route improvements

Storage strategy	Random vs Class-Based vs Dedicated vs Hybrid

Cost analysis	Estimated labour cost per wave and per unit

Improvement analysis	Potential time and cost savings at 5%, 10% and 15%



**one significant limitation: it does not contain actual picking start and completion timestamps. We will need a documented operational time-estimation model to analyse time and labour costs.**





**Our project journey**

1\. Phase 1 — Dataset understanding

&#x20;

&#x20;  Inspect every CSV, understand columns, data types, row counts, relationships and actual business meaning.

2\. Phase 2 — Data quality and preparation

&#x20;

&#x20;  Find missing values, duplicates, inconsistent formats, invalid quantities and unusual picking durations. Preserve the original data.

3\. Phase 3 — Database development

&#x20;

&#x20;  Design an ER diagram, relational schema, MySQL tables, keys, constraints and data-loading scripts.

4\. Phase 4 — Advanced SQL analytics

&#x20;

&#x20;  Build CTEs, window functions, joins, views, stored procedures and KPI queries.

5\. Phase 5 — Operational analysis

&#x20;

&#x20;  Identify productivity gaps, workload imbalance, picking inefficiencies and storage-related opportunities.

6\. Phase 6 — Cost modelling

&#x20;

&#x20;  Add transparent employee cost assumptions and calculate estimated operational costs and savings.

7\. Phase 7 — Optimisation and recommendations

&#x20;

&#x20;  Compare storage strategies and model improvements against the original baseline.

8\. Phase 8 — Portfolio delivery



Data Layers in Database

1. Raw layer - original data .csv
2. Staging layer — Temporary working/import layer - stg\_
3. Curated layer — Cleaned and organized data

**Dimension tables**: Describe things such as customers, products, operators, locations and dates.

&#x20;**Fact tables**: Store measurable business records such as order quantities and picking records.



In Hindi :

Dimension table = किसी चीज़ की जानकारी। जैसे product कौन-सा है, operator कौन है, location कहाँ है।



Fact table = business में क्या activity हुई। जैसे कितने units order हुए या कितने units pick किए गए।



&#x20;  **Complete documentation, GitHub repository, business report, presentation and interview preparation.**



**Instead, use this structure:**

Layer	      What it contains	     Can we modify it?

Raw source	Original CSV files	   No

Staging	     Imported source records	Preserve original values

Curated	    Cleaned, structured records	Yes, with documented transformations

Analytics	Views, summaries and KPIs	Yes



**एक footwear company का warehouse है। Customers shoes के orders देते हैं। Warehouse में अलग-अलग products अलग-अलग locations पर रखे होते हैं। Operators उन locations पर जाकर products pick करते हैं।**



##### **A picking wave** is a group of picking requirements that are processed together as part of a warehouse picking operation.



**Hindi: मान लो warehouse में 50 orders आए। Company इन orders को एक group में organize करके picking के लिए भेजती है। इस group को picking wave समझ सकते हैं।**



**Phase 4 — Business Analysis**

**Our main business question:**



**Which products, operators, picking waves, and warehouse locations create the greatest operational workload, and which storage strategy appears more efficient based on the available data?**



**Phase 5 - Operational Analysis \& Bottleneck Identification**

**Our main objective:**



Identify which products, operators, picking waves and storage locations contribute most to operational workload, and determine which areas deserve improvement.



**In Phase 6- we'll answer a more business-oriented question:**



How much labour effort and estimated operational cost does the warehouse workload represent, and how much could the company potentially save through operational improvements?



हमारे पास कितने units pick हुए और किस operator को कितना workload मिला, यह data है। लेकिन एक unit pick करने में कितना समय लगा और worker को कितनी salary मिलती है, यह नहीं है। इसलिए हम assumptions के आधार पर estimated cost निकालेंगे।



**In Phase 7 -** **Business Recommendations \& Decision Support**

Which warehouse operations should management investigate or improve first, why should they improve them, and what potential business benefit could result?

