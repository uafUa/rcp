# Recipe Management System

A comprehensive pastry recipe management system with gRPC client-server architecture, featuring advanced search, form-based scaling, ingredient management, and shopping list generation.

## Features

✨ **Recipe Management**
- Create, read, update, and delete recipes
- Full-text search with filters (category, difficulty, tags, ingredients, time, servings)
- Photo management with thumbnails
- Recipe scaling based on baking forms

🍰 **Pastry-Specific Features**
- Baking form database (rounds, rectangles, loaf pans, bundt pans)
- Automatic volume-based scaling calculations
- Baking time and temperature adjustments
- Master ingredient list with substitutions

🛒 **Shopping Lists**
- Generate consolidated shopping lists from multiple recipes
- Automatic scaling and ingredient consolidation
- Organized by category
- Track source recipes for each ingredient

🏗️ **Architecture**
- gRPC with Protocol Buffers for efficient communication
- Rust backend with SQLite database
- Slint UI for cross-platform desktop client
- Client-side caching for performance

## Project Structure

```
claude/
├── shared/          # Protocol Buffer definitions and generated code
│   ├── proto/       # .proto files
│   └── src/         # Shared Rust code
├── server/          # gRPC server
│   └── src/
│       ├── calculator/    # Form scaling calculator
│       ├── search/        # Search engine
│       ├── shopping/      # Shopping list generator
│       ├── photo/         # Photo manager
│       └── services/      # gRPC service implementations
└── client/          # Desktop client
    ├── ui/          # Slint UI files
    └── src/         # Client logic
```

## Prerequisites

- Rust 1.70 or later
- Protocol Buffers compiler (protoc) - automatically handled by tonic-build
- SQLite 3 (bundled)

## Building

Build all components:

```bash
cd claude
cargo build --release
```

Build individual components:

```bash
# Server only
cd server
cargo build --release

# Client only
cd client
cargo build --release
```

## Running

### 1. Start the Server

```bash
cd server
cargo run --release
```

The server will:
- Listen on `127.0.0.1:50051` by default
- Create `./data/recipes.db` database
- Create `./data/photos/` directory
- Populate sample data if the database is empty
- Generate `config.toml` if it doesn't exist

Server logs will show:
```
INFO Starting Recipe Management Server...
INFO Initializing database at ./data/recipes.db
INFO Database is empty, populating with sample data...
INFO Populated 12 standard baking forms
INFO Populated 22 master ingredients
INFO Populated 2 sample recipes
INFO Server listening on 127.0.0.1:50051
```

### 2. Start the Client

In a new terminal:

```bash
cd client
cargo run --release
```

The client will:
- Connect to the server at `http://127.0.0.1:50051`
- Load configuration from `config.toml`
- Initialize client-side cache
- Open the Slint UI window

## Configuration

### Server Configuration

Edit [server/config.toml](server/config.toml):

```toml
[server]
host = "127.0.0.1"
port = 50051

[database]
path = "./data/recipes.db"

[photos]
storage_path = "./data/photos"
```

### Client Configuration

Edit [client/config.toml](client/config.toml):

```toml
[server]
address = "http://127.0.0.1:50051"

[cache]
enabled = true
recipe_ttl = 300
search_ttl = 60

[retry]
max_attempts = 3
initial_delay_ms = 100

[timeout]
request_timeout_secs = 30
```

## Usage

### Using the UI

1. **Browse Recipes**: View all recipes in the main list
2. **Search**: Use the search bar and filters (category, difficulty)
3. **View Details**: Click a recipe to see full details
4. **Scale Recipe**: Select a different baking form to scale
5. **Shopping List**: Select multiple recipes and generate a list
6. **Master Ingredients**: Browse the ingredient database

### API Examples

The client provides a programmatic API. See [client/examples/](client/examples/) for detailed examples.

## Sample Data

The server includes pre-populated data:

**Standard Baking Forms:**
- 6", 8", 9", 10", 12" round pans
- 9x13" rectangular pan
- 8x8", 9x9" square pans
- Standard and large loaf pans
- 10", 12" bundt pans

**Master Ingredients:**
- Flours (all-purpose, bread, cake, whole wheat)
- Sugars (granulated, brown, powdered)
- Fats (butter, oil)
- Dairy (milk, cream, buttermilk)
- Eggs (whole, whites, yolks)
- Leavening agents (baking powder, soda, yeast)
- Chocolate and cocoa
- Flavorings (vanilla, salt)

**Sample Recipes:**
- Classic Chocolate Cake (9" round)
- Classic Banana Bread (loaf pan)

## Development

### Running Tests

```bash
# All tests
cargo test

# Server tests only
cd server && cargo test

# Client tests only
cd client && cargo test
```

### Protocol Buffers

The `.proto` files are in [shared/proto/](shared/proto/). After modifying:

```bash
cd shared
cargo build
```

Generated code will be automatically created during build.

### Database Schema

The database schema is defined in [server/src/database.rs](server/src/database.rs).

To reset the database:
```bash
rm server/data/recipes.db
cargo run  # Will recreate with sample data
```

## Architecture Details

### gRPC Services

- **Recipe CRUD**: Create, read, update, delete recipes
- **Search**: Multi-criteria search with full-text indexing
- **Scaling**: Calculate ingredient adjustments for different forms
- **Shopping Lists**: Generate consolidated ingredient lists
- **Master Ingredients**: Manage ingredient database
- **Baking Forms**: Manage form specifications
- **Photos**: Upload, download, delete recipe photos (streaming)

### Form Scaling Algorithm

1. Calculate volume ratio between original and target forms
2. Scale all ingredient quantities proportionally
3. Adjust for surface area differences (moisture loss)
4. Calculate baking time adjustments based on depth
5. Generate warnings for extreme scaling factors
6. Handle special cases (eggs, leavening agents)

### Client-Side Caching

- LRU eviction with configurable limits
- TTL-based expiration
- Automatic invalidation on updates
- Memory-efficient with separate caches per entity type

## Troubleshooting

**Server won't start:**
- Check if port 50051 is already in use
- Ensure write permissions for `./data/` directory
- Check `config.toml` for valid configuration

**Client can't connect:**
- Verify server is running
- Check server address in client `config.toml`
- Ensure firewall allows connections on port 50051

**Database errors:**
- Delete `data/recipes.db` to reset
- Check SQLite version compatibility
- Ensure sufficient disk space

## License

This project is licensed under the MIT License.

## Contributing

Contributions are welcome! Please ensure:
- All tests pass (`cargo test`)
- Code is formatted (`cargo fmt`)
- No clippy warnings (`cargo clippy`)

## Acknowledgments

Built with:
- [Tonic](https://github.com/hyperium/tonic) - gRPC framework
- [Slint](https://slint.dev/) - UI framework
- [SQLite](https://www.sqlite.org/) - Database
- [Rust](https://www.rust-lang.org/) - Programming language
