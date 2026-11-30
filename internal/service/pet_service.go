// internal/service/pet_service.go
package service

import (
	"context"
	"strings"

	"github.com/pethub/api/internal/domain"
)

type PetService struct {
	petRepo domain.PetRepository
}

func NewPetService(petRepo domain.PetRepository) *PetService {
	return &PetService{petRepo: petRepo}
}

func (s *PetService) ListCategories(ctx context.Context) ([]domain.CategorySummary, error) {
	return s.petRepo.GetCategories(ctx)
}

func (s *PetService) ListPetsByCategory(ctx context.Context, rawCategory string) ([]domain.Pet, error) {
	normalized := strings.ToLower(strings.TrimSpace(rawCategory))
	if !domain.IsValidCategory(normalized) {
		return nil, domain.ErrInvalidCategory
	}
	return s.petRepo.GetByCategory(ctx, domain.PetCategory(normalized))
}