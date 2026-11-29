# AniCuevaDemo
![alt text](/stream_hub_mvc/image.png)

Plataforma web de simulación de streaming desarrollada en **Flutter Web** bajo el patrón de arquitectura **Modelo-Vista-Controlador (MVC)**. El sistema integra consumo en tiempo real de la API de **The Movie Database (TMDB)**, persistencia local en el navegador y un sistema de control de acceso basado en 3 roles de usuario.

---

## Características Principales

* **Catálogo Dinámico (TMDB API):** Obtención de tendencias semanales, películas, series, duraciones y metadatos en español (`es-MX`).
* **Interfaz Cinematográfica:** Diseño oscuro inspirado en plataformas de streaming con carrusel principal destacado (*Hero Carousel*), sección **Top 10 del Momento** y barra de navegación con filtros dinámicos (**Inicio**, **Películas**, **Series**, **Género** y **Para ti**).
* **Vista Previa Interactiva (Hover):** Al pasar el cursor sobre cualquier título, se despliega una viñeta con puntuación, duración real, géneros y sinopsis breve.
* **Sistema de Autenticación y 3 Roles:**
  *  **Jefe (Super Admin):** Acceso al *Panel Root* para buscar nuevos títulos en TMDB, agregarlos o eliminarlos de la cartelera oficial, destacar elementos en el carrusel y moderar reseñas.
  *  **Crítico / Newspaper:** Acceso al formulario de crítica verificada dentro de cada título para publicar reseñas de prensa con titular y calificación (1.0 a 5.0 estrellas).
  *  **Usuario Normal (Suscriptor):** Exploración de cartelera, lectura de críticas de prensa y gestión de lista personal de favoritos (*Para ti*).
* **Persistencia Local:** Uso de `shared_preferences` (`LocalStorage` en Web) para conservar la cartelera curada, las reseñas publicadas y los favoritos sin requerir un servidor backend externo.

---

## Arquitectura del Proyecto (MVC)

```text
lib/
├── core/
│   ├── constants/        # Configuración de endpoints TMDB (.env) y paleta de colores
│   └── theme/            # Tema oscuro global de la aplicación
├── models/               # Entidades de datos (UserModel, MediaItemModel, ReviewModel)
├── services/             # Comunicación HTTP con TMDB y almacenamiento en LocalStorage
├── controllers/          # Lógica de negocio y gestión de estado (Provider + ChangeNotifier)
└── views/                # Interfaces de usuario (Login, Home, Detalle y Panel Root)
```
---

## Ejecucion
```bash
    cd stream_hub_mvc 

    flutter run -d web-server 

    ó usar:

    flutter run -d web-server --web-port=8080 
```

