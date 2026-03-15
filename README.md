# Mi Armario - Gestiona tu ropa con estilo

App móvil Flutter para organizar tu armario y crear outfits.

## Funcionalidades

### Armario
- Añadir prendas con nombre, categoría, color, talla, marca y foto
- Filtrar por categoría (Tops, Pantalones, Vestidos, Abrigos, Zapatos, Accesorios...)
- Buscar por nombre, marca o color
- Ver detalle de cada prenda
- Editar y eliminar prendas

### Outfits
- Crear conjuntos combinando prendas del armario
- Asociar una ocasión (trabajo, fiesta, sport...)
- Añadir notas a cada outfit
- Editar y eliminar outfits

## Tecnologías

- **Flutter** – Framework móvil multiplataforma
- **Provider** – Gestión de estado
- **SQLite (sqflite)** – Base de datos local
- **image_picker** – Selección de fotos
- **Google Fonts (Poppins)** – Tipografía

## Estructura del proyecto

```
lib/
├── main.dart
├── theme/
│   └── app_theme.dart        # Colores, tipografía y tema
├── models/
│   ├── clothing_item.dart    # Modelo de prenda
│   └── outfit.dart           # Modelo de outfit
├── database/
│   └── database_helper.dart  # Acceso a SQLite
├── providers/
│   ├── wardrobe_provider.dart # Estado del armario
│   └── outfit_provider.dart   # Estado de los outfits
├── screens/
│   ├── home_screen.dart       # Navegación principal
│   ├── wardrobe_screen.dart   # Lista de prendas
│   ├── add_item_screen.dart   # Añadir/editar prenda
│   ├── item_detail_screen.dart # Detalle de prenda
│   ├── outfits_screen.dart    # Lista de outfits
│   └── add_outfit_screen.dart # Crear/editar outfit
└── widgets/
    ├── clothing_card.dart     # Tarjeta de prenda
    ├── category_filter.dart   # Filtros de categoría
    └── outfit_card.dart       # Tarjeta de outfit
```

## Cómo ejecutar

```bash
flutter pub get
flutter run
```
