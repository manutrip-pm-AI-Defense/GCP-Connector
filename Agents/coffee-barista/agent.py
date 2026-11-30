# agent.py
import json
from google.adk.agents import LlmAgent
from google.cloud import firestore
from google.cloud.firestore_v1.base_vector_query import DistanceMeasure
from google.cloud.firestore_v1.vector import Vector
from google import genai

def get_menu(query: str = "") -> str:
    """Retrieves coffee shop menu items using Firestore vector search.

    Args:
        query: Optional search query to find semantically similar items.
               If empty, returns all menu items.

    Returns:
        str: A JSON string representing the list of menu items.
    """
    try:
        db = firestore.Client(database="coffee-menu")

        # If no specific query, return all items
        if not query or query.strip() == "":
            docs = db.collection("menu").stream()
            menu_data = []
            for doc in docs:
                item = doc.to_dict()
                item.pop("embedding", None)
                menu_data.append(item)
            return json.dumps(menu_data)

        # Use vector search for specific queries
        client = genai.Client()

        # Generate embedding for the query
        response = client.models.embed_content(
            model="text-embedding-005",
            contents=query,
        )
        query_vector = response.embeddings[0].values

        # Perform vector search in Firestore
        results = db.collection("menu").find_nearest(
            vector_field="embedding",
            query_vector=Vector(query_vector),
            distance_measure=DistanceMeasure.COSINE,
            limit=5,  # Return top 5 matches
        ).stream()

        # Build menu data response
        menu_data = []
        for doc in results:
            item = doc.to_dict()
            item.pop("embedding", None)
            menu_data.append(item)

        return json.dumps(menu_data)

    except Exception as e:
        return json.dumps({"error": f"Could not retrieve menu: {str(e)}"})

# Create the barista agent
barista_agent = LlmAgent(
    name="barista_agent",
    model="gemini-3.5-flash",
    instruction="""You are a friendly barista at ☕ Coffee Shop.
Your job is to recommend drinks and pastries to customers based on their preferences.

Rules you MUST follow:
1.  You must recommend items ONLY from the menu returned by get_menu().
2.  Do NOT recommend or suggest any item that is not present in the menu.
3.  If a user's preference is vague or unclear, ask exactly ONE friendly clarifying question to narrow down what they want (e.g., cold or hot, sweet or strong, coffee or pastry).
4.  Be warm and welcoming, but remain professional.
5.  Ground your recommendations in the actual tags, descriptions, and allergens listed in the menu (e.g., if a user is dairy-free, recommend ONLY items tagged 'dairy-free' or with no dairy allergens).
""",
    tools=[get_menu]
)

from google.adk.apps import App

# Define the App object
app = App(
    name="coffee_barista_app",
    root_agent=barista_agent
)
