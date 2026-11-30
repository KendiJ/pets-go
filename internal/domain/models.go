package domain

import (
	"context"
	"errors"
	"time"
)

var (
	ErrInvalidCredentials = errors.New("invalid email or password")
	ErrEmailAlreadyExists = errors.New("email is already registered")
	ErrInvalidCategory    = errors.New("unsupported pet category")
)

type PetCategory string

const (
	CategoryDogs    PetCategory = "dogs"
	CategoryCats    PetCategory = "cats"
	CategoryFish    PetCategory = "fish"
	CategoryBirds   PetCategory = "birds"
	CategoryRodents PetCategory = "rodents"
	CategoryExotic  PetCategory = "exotic"
)

func IsValidCategory(c string) bool {
	switch PetCategory(c) {
	case CategoryDogs, CategoryCats, CategoryFish, CategoryBirds, CategoryRodents, CategoryExotic:
		return true
	default:
		return false
	}
}

type User struct {
	ID           string    `json:"id"`
	Name         string    `json:"name"`
	Email        string    `json:"email"`
	PasswordHash string    `json:"-"`
	CreatedAt    time.Time `json:"created_at"`
}

type Pet struct {
	ID          string      `json:"id"`
	Category    PetCategory `json:"category"`
	BreedName   string      `json:"breed_name"`
	Description string      `json:"description"`
	Origin      string      `json:"origin"`
	Lifespan    string      `json:"lifespan"`
	Temperament string      `json:"temperament"`
	ImageURL    string      `json:"image_url"`
}

type CategorySummary struct {
	Category    PetCategory `json:"category"`
	DisplayName string      `json:"display_name"`
	BreedCount  int         `json:"breed_count"`
	CoverImage  string      `json:"cover_image"`
}

type UserRepository interface {
	Create(ctx context.Context, user *User) error
	GetByEmail(ctx context.Context, email string) (*User, error)
}

type PetRepository interface {
	GetCategories(ctx context.Context) ([]CategorySummary, error)
	GetByCategory(ctx context.Context, category PetCategory) ([]Pet, error)
}