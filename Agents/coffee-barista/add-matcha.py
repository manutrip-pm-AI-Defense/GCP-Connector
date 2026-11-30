"""Add Matcha Green Tea Latte to Firestore menu"""
import os
from google import genai
from google.cloud import firestore
from google.cloud.firestore_v1.vector import Vector

# Set environment variables
os.environ["PROJECT_ID"] = "gcp-gcpmanupmplaygr-nprd-56436"
os.environ["REGION"] = "us-west1"

db = firestore.Client(database='coffee-menu', project=os.environ.get('PROJECT_ID'))
client = genai.Client(
   vertexai=True,
   project=os.environ.get('PROJECT_ID'),
   location=os.environ.get('REGION', 'us-central1')
)

name = 'Matcha Green Tea Latte'
desc = 'Creamy steamed oat milk infused with premium Japanese matcha powder.'
res = client.models.embed_content(
   model='text-embedding-005',
   contents=f'{name}: {desc}'
)
embedding = res.embeddings[0].values

db.collection('menu').document('matcha-latte').set({
   'name': name,
   'description': desc,
   'price': 5.50,
   'tags': ['sweet', 'hot', 'dairy-free'],
   'allergens': [],
   'embedding': Vector(embedding)
})

print('✅ Successfully added Matcha Green Tea Latte with vector embeddings!')
print('🔄 Refresh your app to see the new menu item!')
