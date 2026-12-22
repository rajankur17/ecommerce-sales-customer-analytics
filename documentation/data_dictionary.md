

\# Data Dictionary



\## 1. Fact Sales Table (`fact\_sales`)



This table contains sales transaction records. Each row represents a sales line associated with an order, product, and customer.



\- `order\_number` – Identifier of the sales order.

\- `product\_key` – Key used to connect a sales record with the product dimension.

\- `customer\_key` – Key used to connect a sales record with the customer dimension.

\- `order\_date` – Date when the order was placed.

\- `shipping\_date` – Date when the order was shipped.

\- `due\_date` – Due date associated with the order.

\- `sales\_amount` – Sales amount recorded for the transaction.

\- `quantity` – Number of units recorded in the sales transaction.

\- `price` – Price recorded for the product.



\## 2. Customer Table (`dim\_customers`)



This table contains customer details used for customer-level analysis.



\- `customer\_key` – Key used to connect customer records with the sales table.

\- `customer\_id` – Customer identifier.

\- `customer\_number` – Customer reference number.

\- `first\_name` – Customer's first name.

\- `last\_name` – Customer's last name.

\- `country` – Customer's country.

\- `marital\_status` – Marital status recorded in the dataset.

\- `gender` – Gender value recorded in the dataset.

\- `birthdate` – Customer's date of birth.

\- `create\_date` – Date associated with the creation of the customer record.



\## 3. Product Table (`dim\_products`)



This table contains product information used for product and category-level analysis.



\- `product\_key` – Key used to connect product records with the sales table.

\- `product\_id` – Product identifier.

\- `product\_number` – Product reference number.

\- `product\_name` – Name of the product.

\- `category\_id` – Identifier of the product category.

\- `category` – Product category.

\- `subcategory` – Product subcategory.

\- `maintenance` – Maintenance-related value recorded for the product.

\- `cost` – Cost value recorded for the product.

\- `product\_line` – Product line classification.

\- `start\_date` – Start date associated with the product record.



\## Table Relationships



\- `fact\_sales.customer\_key` connects to `dim\_customers.customer\_key`.

\- `fact\_sales.product\_key` connects to `dim\_products.product\_key`.



These relationships allow sales transactions to be analyzed by customer, product, category, and other available attributes.



