// internal/transport/http/pet_handler.go
package httptransport

import (
	"errors"
	"fmt"
	"net/http"

	"github.com/pethub/api/internal/domain"
	"github.com/pethub/api/internal/service"
)

type PetHandler struct {
	petService *service.PetService
}

func NewPetHandler(petService *service.PetService) *PetHandler {
	return &PetHandler{petService: petService}
}

func (h *PetHandler) GetCategories(w http.ResponseWriter, r *http.Request) {
	userName := UserNameFromContext(r.Context())
	categories, err := h.petService.ListCategories(r.Context())
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to load pet categories")
		return
	}

	writeJSON(w, http.StatusOK, map[string]any{
		"greeting":   fmt.Sprintf("Welcome back, %s! Which pet family would you like to explore today?", userName),
		"user_name":  userName,
		"categories": categories,
	})
}

func (h *PetHandler) GetPetsByCategory(w http.ResponseWriter, r *http.Request) {
	categoryParam := r.PathValue("category")
	pets, err := h.petService.ListPetsByCategory(r.Context(), categoryParam)
	if err != nil {
		if errors.Is(err, domain.ErrInvalidCategory) {
			writeError(w, http.StatusBadRequest, err.Error())
			return
		}
		writeError(w, http.StatusInternalServerError, "failed to fetch pets for category")
		return
	}

	writeJSON(w, http.StatusOK, map[string]any{
		"category": categoryParam,
		"count":    len(pets),
		"pets":     pets,
	})
}