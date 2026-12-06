
package domain

import "testing"

func TestIsValidCategory(t *testing.T) {
	tests := []struct {
		name     string
		category string
		want     bool
	}{
		{"dogs is valid", "dogs", true},
		{"cats is valid", "cats", true},
		{"fish is valid", "fish", true},
		{"birds is valid", "birds", true},
		{"rodents is valid", "rodents", true},
		{"exotic is valid", "exotic", true},
		{"unknown category is invalid", "dinosaurs", false},
		{"empty category is invalid", "", false},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := IsValidCategory(tt.category)

			if got != tt.want {
				t.Errorf(
					"IsValidCategory(%q) = %v, want %v",
					tt.category,
					got,
					tt.want,
				)
			}
		})
	}
}
