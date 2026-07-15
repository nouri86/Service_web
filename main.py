from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional

app = FastAPI(title="ServiceWeb CRUD")

# --- In-memory "database" ---
items: dict[int, dict] = {}
next_id = 1


class Item(BaseModel):
    name: str
    description: Optional[str] = None
    price: float


class ItemOut(Item):
    id: int


@app.get("/")
def root():
    return {"message": "ServiceWeb CRUD API is running"}


@app.post("/items", response_model=ItemOut)
def create_item(item: Item):
    global next_id
    new_item = {"id": next_id, **item.model_dump()}
    items[next_id] = new_item
    next_id += 1
    return new_item


@app.get("/items", response_model=list[ItemOut])
def list_items():
    return list(items.values())


@app.get("/items/{item_id}", response_model=ItemOut)
def get_item(item_id: int):
    if item_id not in items:
        raise HTTPException(status_code=404, detail="Item not found")
    return items[item_id]


@app.put("/items/{item_id}", response_model=ItemOut)
def update_item(item_id: int, item: Item):
    if item_id not in items:
        raise HTTPException(status_code=404, detail="Item not found")
    updated = {"id": item_id, **item.model_dump()}
    items[item_id] = updated
    return updated


@app.delete("/items/{item_id}")
def delete_item(item_id: int):
    if item_id not in items:
        raise HTTPException(status_code=404, detail="Item not found")
    del items[item_id]
    return {"message": f"Item {item_id} deleted"}