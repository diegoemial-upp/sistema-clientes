package main

import (
	"context"
	"fmt"
	"log"
	"os"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/joho/godotenv"
)

func main() {
	if err := godotenv.Load(); err != nil {
		log.Fatal("No se encontró el archivo .env")
	}

	databaseURL := os.Getenv("DATABASE_URL")
	if databaseURL == "" {
		log.Fatal("DATABASE_URL no está configurada")
	}

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	pool, err := pgxpool.New(ctx, databaseURL)
	if err != nil {
		log.Fatal("Error al crear la conexión: ", err)
	}
	defer pool.Close()

	if err := pool.Ping(ctx); err != nil {
		log.Fatal("No se pudo conectar a PostgreSQL: ", err)
	}

	var database, user string
	err = pool.QueryRow(ctx,
		"SELECT current_database(), current_user",
	).Scan(&database, &user)

	if err != nil {
		log.Fatal(err)
	}

	fmt.Println("¡Conexión exitosa!")
	fmt.Println("Base de datos:", database)
	fmt.Println("Usuario:", user)
}
