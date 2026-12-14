package main

import (
	"fmt"
	"log"
	"net/http"

	"github.com/joho/godotenv"

	"sistema-clientes/backend/internal/database"
)

func main() {
	// Cargar variables de entorno
	if err := godotenv.Load(); err != nil {
		log.Println("No se encontró .env; se usarán variables del sistema")
	}

	// Conectar con PostgreSQL
	db, err := database.Connect()
	if err != nil {
		log.Fatalf("Error al conectar con PostgreSQL: %v", err)
	}
	defer db.Close()

	log.Println("Conexión con PostgreSQL establecida correctamente")

	// Configurar rutas HTTP
	mux := http.NewServeMux()

	mux.HandleFunc("GET /api/health", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")

		fmt.Fprintln(w, `{
			"status": "ok",
			"database": "connected",
			"message": "API funcionando correctamente"
		}`)
	})

	// Iniciar servidor
	server := &http.Server{
		Addr:    ":8080",
		Handler: mux,
	}

	log.Println("Servidor iniciado en http://localhost:8080")

	if err := server.ListenAndServe(); err != nil {
		log.Fatal(err)
	}
}
