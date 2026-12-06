
package httptransport

import (
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestHealthzReturnsOK(t *testing.T) {
	router := NewRouter(nil, "test-secret", nil, nil)

	req := httptest.NewRequest(http.MethodGet, "/healthz", nil)
	rec := httptest.NewRecorder()

	router.ServeHTTP(rec, req)

	if rec.Code != http.StatusOK {
		t.Fatalf("expected status %d, got %d",
			http.StatusOK, rec.Code)
	}

	if rec.Body.String() == "" {
		t.Fatal("expected a response body")
	}
}

func TestProtectedPetRouteRejectsMissingToken(t *testing.T) {
	router := NewRouter(nil, "test-secret", nil, nil)

	req := httptest.NewRequest(
		http.MethodGet,
		"/api/v1/pets/categories",
		nil,
	)
	rec := httptest.NewRecorder()

	router.ServeHTTP(rec, req)

	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("expected status %d, got %d",
			http.StatusUnauthorized, rec.Code)
	}
}
