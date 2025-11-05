# Real Estate Crowdfunding Platform

Real estate crowdfunding platforms democratize property investment by pooling capital from multiple investors. This Clarity contract manages the complete investment lifecycle: deal sourcing, investor accreditation, capital raising, and distribution processing.

Operators create deals with target raise amounts and minimum investments. The platform requires investor verification before allowing investments, checking both accreditation status and KYC completion. When verified investors commit capital, the contract calculates equity percentages based on their contribution relative to the target raise. Deals track raised amounts in real-time and operators can close them once funding goals are met.

Distribution processing handles rental income, refinance proceeds, or sale distributions. Each distribution records the type, total amount, date, and per-share payout rate. The composite key structure allows multiple distributions per deal over the investment lifetime, which is essential for income-producing real estate investments.
