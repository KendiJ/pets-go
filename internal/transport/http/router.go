// internal/transport/http/router.go
package httptransport

import (
	"context"
	"net/http"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
)

func NewRouter(
	db *pgxpool.Pool,
	jwtSecret string,
	authHandler *AuthHandler,
	petHandler *PetHandler,
) http.Handler {
	mux := http.NewServeMux()

	// Kubernetes Liveness & Readiness Probes
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, map[string]string{"status": "alive"})
	})
	mux.HandleFunc("GET /readyz", func(w http.ResponseWriter, r *http.Request) {
		ctx, cancel := context.WithTimeout(r.Context(), 2*time.Second)
		defer cancel()
		if err := db.Ping(ctx); err != nil {
			writeError(w, http.StatusServiceUnavailable, "database not ready")
			return
		}
		writeJSON(w, http.StatusOK, map[string]string{"status": "ready"})
	})

	// Public Auth Endpoints
	mux.HandleFunc("POST /api/v1/auth/register", authHandler.Register)
	mux.HandleFunc("POST /api/v1/auth/login", authHandler.Login)

	// Protected Pet Endpoints
	mux.HandleFunc("GET /api/v1/pets/categories", AuthMiddleware(jwtSecret, petHandler.GetCategories))
	mux.HandleFunc("GET /api/v1/pets/categories/{category}", AuthMiddleware(jwtSecret, petHandler.GetPetsByCategory))

	return CORSMiddleware(mux)
}