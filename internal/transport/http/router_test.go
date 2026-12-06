
package httptransport

import (
	"net/http"
	"net/http/httptest"
	"testing"
)


func TestVersionReturnsCommitSHA(t *testing.T) {
	t.Setenv("APP_VERSION", "abc123")

	router := NewRouter(nil, "test-secret", nil, nil)

	req := httptest.NewRequest(http.MethodGet, "/version", nil)
	rec := httptest.NewRecorder()

	router.ServeHTTP(rec, req)

	if rec.Code != http.StatusOK {
		t.Fatalf("expected status 200, got %d", rec.Code)
	}

	if rec.Body.String() != "abc123" {
		t.Errorf("expected abc123, got %q", rec.Body.String())
	}
}

func TestVersionDefaultsToDevelopment(t *testing.T) {
	t.Setenv("APP_VERSION", "")

	router := NewRouter(nil, "test-secret", nil, nil)

	req := httptest.NewRequest(http.MethodGet, "/version", nil)
	rec := httptest.NewRecorder()

	router.ServeHTTP(rec, req)

	if rec.Code != http.StatusOK {
		t.Fatalf("expected status 200, got %d", rec.Code)
	}

	if rec.Body.String() != "development" {
		t.Errorf("expected development, got %q", rec.Body.String())
	}
}
