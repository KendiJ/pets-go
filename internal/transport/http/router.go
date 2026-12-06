
package httptransport

import (
	"context"
	"net/http"
	"os"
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

	// Kubernetes Liveness Probe
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, map[string]string{
			"status": "alive",
		})
	})

	// Kubernetes Readiness Probe
	mux.HandleFunc("GET /readyz", func(w http.ResponseWriter, r *http.Request) {
		ctx, cancel := context.WithTimeout(r.Context(), 2*time.Second)
		defer cancel()

		if err := db.Ping(ctx); err != nil {
			writeError(w, http.StatusServiceUnavailable, "database not ready")
			return
		}

		writeJSON(w, http.StatusOK, map[string]string{
			"status": "ready",
		})
	})

	// Application Version - CI/CD Deployment Verification
	mux.HandleFunc("GET /version", func(w http.ResponseWriter, r *http.Request) {
		version := os.Getenv("APP_VERSION")

		if version == "" {
			version = "development"
		}

		w.Header().Set("Content-Type", "text/plain")
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte(version))
	})

	// Public Auth Endpoints
	mux.HandleFunc("POST /api/v1/auth/register", authHandler.Register)
	mux.HandleFunc("POST /api/v1/auth/login", authHandler.Login)

	// Protected Pet Endpoints
	mux.HandleFunc("GET /api/v1/pets/categories", AuthMiddleware(jwtSecret, petHandler.GetCategories))
	mux.HandleFunc("GET /api/v1/pets/categories/{category}", AuthMiddleware(jwtSecret, petHandler.GetPetsByCategory))

	return CORSMiddleware(mux)
}
