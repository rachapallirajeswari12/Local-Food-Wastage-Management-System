import streamlit as st
import pandas as pd
import psycopg2
import plotly.express as px

# ---------------- PAGE CONFIG (MUST BE FIRST) ----------------
st.set_page_config(
    page_title="Local Food Wastage System",
    layout="wide"
)

# ---------------- LOGIN SYSTEM ----------------
def login():
    st.title("🔐 Login Page")

    username = st.text_input("Username")
    password = st.text_input("Password", type="password")

    if st.button("Login"):
        if username == "admin" and password == "admin123":
            st.session_state["login"] = True
        else:
            st.error("Invalid Credentials")

if "login" not in st.session_state:
    login()
    st.stop()

# ---------------- MAIN TITLE ----------------
st.title("🍲 Local Food Wastage Management System")

# ---------------- DATABASE CONNECTION ----------------
conn = psycopg2.connect(
    host="localhost",
    port=5432,
    database="food_wastage_project",
    user="postgres",
    password="postgres"
)

# ---------------- LOAD TABLES ----------------
providers = pd.read_sql("SELECT * FROM providers", conn)
receivers = pd.read_sql("SELECT * FROM receivers", conn)
food = pd.read_sql("SELECT * FROM food_listings", conn)
claims = pd.read_sql("SELECT * FROM claims", conn)

# ---------------- SIDEBAR FILTERS ----------------
st.sidebar.header("Filters")

location_filter = st.sidebar.selectbox(
    "Location",
    ["All"] + sorted(food["location"].dropna().unique())
)

meal_filter = st.sidebar.selectbox(
    "Meal Type",
    ["All"] + sorted(food["meal_type"].dropna().unique())
)

food_filter = st.sidebar.selectbox(
    "Food Type",
    ["All"] + sorted(food["food_type"].dropna().unique())
)

provider_filter = st.sidebar.selectbox(
    "Provider Type",
    ["All"] + sorted(food["provider_type"].dropna().unique())
)

filtered_food = food.copy()

if location_filter != "All":
    filtered_food = filtered_food[filtered_food["location"] == location_filter]

if meal_filter != "All":
    filtered_food = filtered_food[filtered_food["meal_type"] == meal_filter]

if food_filter != "All":
    filtered_food = filtered_food[filtered_food["food_type"] == food_filter]

if provider_filter != "All":
    filtered_food = filtered_food[filtered_food["provider_type"] == provider_filter]

# ---------------- KPI DASHBOARD ----------------
st.subheader("📊 Dashboard KPIs")

col1, col2, col3, col4 = st.columns(4)

col1.metric("Food Items", len(filtered_food))
col2.metric("Total Quantity", int(filtered_food["quantity"].sum()))
col3.metric("Providers", filtered_food["provider_id"].nunique())
col4.metric("Total Claims", len(claims))

# ---------------- DATA TABLE ----------------
st.subheader("📦 Food Listings")
st.dataframe(filtered_food)

# ---------------- FOOD TYPE CHART ----------------
st.subheader("🍱 Food Type Distribution")

food_chart = filtered_food.groupby("food_type")["quantity"].sum().reset_index()

fig1 = px.bar(food_chart, x="food_type", y="quantity", title="Food Type vs Quantity")
st.plotly_chart(fig1)

# ---------------- MEAL TYPE CHART ----------------
st.subheader("🍽 Meal Type Distribution")

meal_chart = filtered_food.groupby("meal_type")["quantity"].sum().reset_index()

fig2 = px.bar(meal_chart, x="meal_type", y="quantity", title="Meal Type vs Quantity")
st.plotly_chart(fig2)

# ---------------- TOP LOCATIONS ----------------
st.subheader("📍 Top Locations")

location_chart = filtered_food.groupby("location")["quantity"].sum().sort_values(ascending=False).head(10).reset_index()

fig3 = px.bar(location_chart, x="location", y="quantity", title="Top 10 Locations")
st.plotly_chart(fig3)

# ---------------- CLAIM STATUS ----------------
st.subheader("📌 Claim Status Distribution")

claim_status = claims["status"].value_counts().reset_index()
claim_status.columns = ["status", "count"]

fig4 = px.pie(claim_status, names="status", values="count", title="Claim Status")
st.plotly_chart(fig4)

# ---------------- PROVIDER TABLE ----------------
st.subheader("🏢 Provider Details")

st.dataframe(providers[["provider_id", "name", "type", "city", "contact"]])

# ---------------- DOWNLOAD BUTTON ----------------
csv = filtered_food.to_csv(index=False)

st.download_button(
    "📥 Download Data",
    csv,
    "food_data.csv",
    "text/csv"
)

# ---------------- CLOSE CONNECTION ----------------
conn.close()