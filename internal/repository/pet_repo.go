// internal/repository/pet_repo.go
package repository

import (
	"context"
	"strings"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/pethub/api/internal/domain"
)

type PostgresPetRepo struct {
	db *pgxpool.Pool
}

func NewPostgresPetRepo(db *pgxpool.Pool) *PostgresPetRepo {
	return &PostgresPetRepo{db: db}
}

func (r *PostgresPetRepo) GetCategories(ctx context.Context) ([]domain.CategorySummary, error) {
	query := `
		SELECT category, COUNT(*) AS breed_count, MIN(image_url) AS cover_image
		FROM pets
		GROUP BY category
		ORDER BY CASE category
			WHEN 'dogs' THEN 1
			WHEN 'cats' THEN 2
			WHEN 'fish' THEN 3
			WHEN 'birds' THEN 4
			WHEN 'rodents' THEN 5
			WHEN 'exotic' THEN 6
			ELSE 7
		END
	`
	rows, err := r.db.Query(ctx, query)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var categories []domain.CategorySummary
	for rows.Next() {
		var c domain.CategorySummary
		if err := rows.Scan(&c.Category, &c.BreedCount, &c.CoverImage); err != nil {
			return nil, err
		}
		raw := string(c.Category)
		if raw == "exotic" {
			c.DisplayName = "Exotic Pets"
		} else {
			c.DisplayName = strings.ToUpper(raw[:1]) + raw[1:]
		}
		categories = append(categories, c)
	}
	return categories, rows.Err()
}

func (r *PostgresPetRepo) GetByCategory(ctx context.Context, category domain.PetCategory) ([]domain.Pet, error) {
	query := `
		SELECT id, category, breed_name, description, origin, lifespan, temperament, image_url
		FROM pets
		WHERE category = $1
		ORDER BY breed_name ASC
	`
	rows, err := r.db.Query(ctx, query, string(category))
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var pets []domain.Pet
	for rows.Next() {
		var p domain.Pet
		if err := rows.Scan(
			&p.ID, &p.Category, &p.BreedName, &p.Description,
			&p.Origin, &p.Lifespan, &p.Temperament, &p.ImageURL,
		); err != nil {
			return nil, err
		}
		pets = append(pets, p)
	}
	return pets, rows.Err()
}