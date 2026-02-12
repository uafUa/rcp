use shared::{BakingAdjustments, BakingForm, Ingredient, IngredientSet};
use std::f64::consts::PI;

pub struct FormCalculator;

impl FormCalculator {
    pub fn new() -> Self {
        FormCalculator
    }

    /// Calculate the scaling factor between two baking forms based on volume
    pub fn calculate_scaling_factor(&self, from_form: &BakingForm, to_form: &BakingForm) -> f64 {
        if from_form.volume_ml == 0.0 {
            return 1.0;
        }
        to_form.volume_ml / from_form.volume_ml
    }

    /// Calculate volume for a baking form based on its shape and dimensions
    pub fn calculate_volume(&self, form: &BakingForm) -> f64 {
        match form.shape.as_str() {
            "round" => {
                if let (Some(diameter), Some(height)) = (form.diameter_cm, form.height_cm) {
                    let radius = diameter / 2.0;
                    PI * radius * radius * height
                } else {
                    form.volume_ml
                }
            }
            "rectangular" | "square" | "loaf" => {
                if let (Some(length), Some(width), Some(height)) =
                    (form.length_cm, form.width_cm, form.height_cm)
                {
                    length * width * height
                } else {
                    form.volume_ml
                }
            }
            "bundt" => {
                // Bundt approximation (about 75% of cylinder due to center hole)
                if let (Some(diameter), Some(height)) = (form.diameter_cm, form.height_cm) {
                    let radius = diameter / 2.0;
                    0.75 * PI * radius * radius * height
                } else {
                    form.volume_ml
                }
            }
            _ => form.volume_ml,
        }
    }

    /// Calculate surface area for a baking form
    pub fn calculate_surface_area(&self, form: &BakingForm) -> f64 {
        match form.shape.as_str() {
            "round" => {
                if let Some(diameter) = form.diameter_cm {
                    let radius = diameter / 2.0;
                    PI * radius * radius
                } else {
                    form.surface_area_cm2
                }
            }
            "rectangular" | "loaf" => {
                if let (Some(length), Some(width)) = (form.length_cm, form.width_cm) {
                    length * width
                } else {
                    form.surface_area_cm2
                }
            }
            "square" => {
                if let Some(length) = form.length_cm {
                    length * length
                } else {
                    form.surface_area_cm2
                }
            }
            "bundt" => {
                // Bundt has complex surface area, use stored value
                form.surface_area_cm2
            }
            _ => form.surface_area_cm2,
        }
    }

    /// Scale ingredients based on a scaling factor
    pub fn scale_ingredients(
        &self,
        ingredients: &[Ingredient],
        scaling_factor: f64,
    ) -> Vec<Ingredient> {
        ingredients
            .iter()
            .map(|ing| {
                let mut scaled = ing.clone();
                scaled.quantity = self.scale_quantity(ing.quantity, scaling_factor, &ing.unit);
                scaled
            })
            .collect()
    }

    /// Scale ingredient sets
    pub fn scale_ingredient_sets(
        &self,
        sets: &[IngredientSet],
        scaling_factor: f64,
    ) -> Vec<IngredientSet> {
        sets.iter()
            .map(|set| {
                let mut scaled_set = set.clone();
                scaled_set.ingredients = self.scale_ingredients(&set.ingredients, scaling_factor);
                scaled_set
            })
            .collect()
    }

    /// Scale a quantity with special handling for certain units
    fn scale_quantity(&self, quantity: f64, factor: f64, unit: &str) -> f64 {
        let scaled = quantity * factor;

        // Round to reasonable precision based on the quantity size
        if scaled < 1.0 {
            // Round to 2 decimal places for small quantities
            (scaled * 100.0).round() / 100.0
        } else if scaled < 10.0 {
            // Round to 1 decimal place for medium quantities
            (scaled * 10.0).round() / 10.0
        } else {
            // Round to nearest whole number for large quantities
            scaled.round()
        }
    }

    /// Calculate baking time and temperature adjustments based on form change
    pub fn calculate_baking_adjustments(
        &self,
        original_form: &BakingForm,
        new_form: &BakingForm,
        original_bake_time: Option<i32>,
        original_temperature: Option<i32>,
    ) -> BakingAdjustments {
        let mut notes = Vec::new();
        let mut adjusted_time = original_bake_time;
        let adjusted_temp = original_temperature; // Temperature usually stays the same

        if let (Some(time), Some(orig_height), Some(new_height)) = (
            original_bake_time,
            original_form.height_cm,
            new_form.height_cm,
        ) {
            // Adjust baking time based on depth change
            let depth_ratio = new_height / orig_height;

            if depth_ratio < 0.75 {
                // Shallower pan - reduce time
                let time_factor = 0.75 + (depth_ratio * 0.25);
                adjusted_time = Some((time as f64 * time_factor) as i32);
                notes.push(format!(
                    "Shallower pan: reduce baking time to approximately {} minutes",
                    adjusted_time.unwrap()
                ));
                notes.push("Check for doneness 5 minutes earlier than suggested time".to_string());
            } else if depth_ratio > 1.25 {
                // Deeper pan - increase time
                let time_factor = 0.75 + (depth_ratio * 0.25);
                adjusted_time = Some((time as f64 * time_factor) as i32);
                notes.push(format!(
                    "Deeper pan: increase baking time to approximately {} minutes",
                    adjusted_time.unwrap()
                ));
                notes.push(
                    "Check for doneness with toothpick before removing from oven".to_string(),
                );
            } else {
                notes.push(
                    "Similar depth: baking time should remain approximately the same".to_string(),
                );
            }
        }

        // Check if shape change affects baking
        if original_form.shape != new_form.shape {
            notes.push("Different pan shape: monitor closely and check for doneness".to_string());
        }

        // Check scaling factor extremes
        let scaling_factor = self.calculate_scaling_factor(original_form, new_form);
        if scaling_factor < 0.5 {
            notes.push(
                "Warning: Scaling factor is very small. Check doneness frequently.".to_string(),
            );
        } else if scaling_factor > 2.0 {
            notes.push(
                "Warning: Scaling factor is very large. May need to adjust oven rack position."
                    .to_string(),
            );
        }

        BakingAdjustments {
            adjusted_bake_time_minutes: adjusted_time,
            adjusted_temperature: adjusted_temp,
            notes,
        }
    }

    /// Generate warnings for extreme scaling scenarios
    pub fn generate_scaling_warnings(
        &self,
        scaling_factor: f64,
        scaled_ingredients: &[IngredientSet],
    ) -> Vec<String> {
        let mut warnings = Vec::new();

        // Check for extreme scaling factors
        if scaling_factor < 0.25 {
            warnings.push("Very small scaling factor (< 0.25×). Recipe may be difficult to execute with such small quantities.".to_string());
        } else if scaling_factor > 4.0 {
            warnings.push(
                "Very large scaling factor (> 4×). Consider making multiple batches instead."
                    .to_string(),
            );
        }

        // Check for impractical ingredient quantities
        for set in scaled_ingredients {
            for ingredient in &set.ingredients {
                if ingredient.quantity < 0.5 && ingredient.unit.contains("g") {
                    warnings.push(format!(
                        "Very small quantity for {}: {}{} may be difficult to measure accurately",
                        ingredient.name, ingredient.quantity, ingredient.unit
                    ));
                }
                if ingredient.quantity > 2000.0 && ingredient.unit.contains("g") {
                    warnings.push(format!(
                        "Very large quantity for {}: {}{}. Consider dividing into batches",
                        ingredient.name, ingredient.quantity, ingredient.unit
                    ));
                }

                // Special handling for eggs
                if ingredient.name.to_lowercase().contains("egg") {
                    let egg_count = ingredient.quantity;
                    if egg_count - egg_count.floor() > 0.2 && egg_count - egg_count.floor() < 0.8 {
                        let whole = egg_count.floor() as i32;
                        warnings.push(format!(
                            "Fractional egg count for {}: {} eggs. Consider using {} whole eggs plus 1 yolk or white",
                            ingredient.name, egg_count, whole
                        ));
                    }
                }
            }
        }

        warnings
    }

    /// Create a standard baking form with calculated dimensions
    pub fn create_round_form(diameter_inches: f64, height_cm: f64) -> BakingForm {
        let diameter_cm = diameter_inches * 2.54;
        let radius = diameter_cm / 2.0;
        let volume_ml = PI * radius * radius * height_cm;
        let surface_area = PI * radius * radius;

        BakingForm {
            id: None,
            name: format!("{}\" Round Pan", diameter_inches),
            shape: "round".to_string(),
            volume_ml,
            surface_area_cm2: surface_area,
            diameter_cm: Some(diameter_cm),
            length_cm: None,
            width_cm: None,
            height_cm: Some(height_cm),
            is_standard: true,
        }
    }

    /// Create a rectangular form
    pub fn create_rectangular_form(length_cm: f64, width_cm: f64, height_cm: f64) -> BakingForm {
        let volume_ml = length_cm * width_cm * height_cm;
        let surface_area = length_cm * width_cm;

        BakingForm {
            id: None,
            name: format!("{}x{} cm Rectangular Pan", length_cm, width_cm),
            shape: "rectangular".to_string(),
            volume_ml,
            surface_area_cm2: surface_area,
            diameter_cm: None,
            length_cm: Some(length_cm),
            width_cm: Some(width_cm),
            height_cm: Some(height_cm),
            is_standard: true,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_scaling_factor_calculation() {
        let calculator = FormCalculator::new();

        let form_8inch = FormCalculator::create_round_form(8.0, 5.0);
        let form_9inch = FormCalculator::create_round_form(9.0, 5.0);

        let scaling_factor = calculator.calculate_scaling_factor(&form_8inch, &form_9inch);

        // 9" pan should be about 1.27x the volume of 8" pan
        assert!((scaling_factor - 1.27).abs() < 0.05);
    }

    #[test]
    fn test_ingredient_scaling() {
        let calculator = FormCalculator::new();

        let ingredients = vec![Ingredient {
            id: None,
            master_ingredient_id: None,
            name: "Flour".to_string(),
            quantity: 200.0,
            unit: "g".to_string(),
            notes: None,
            is_sub_recipe: Some(false),
            sub_recipe_id: None,
            unit_id: None,
            measurement_unit: None,
            sub_recipe_name: None,
            sub_recipe_servings: None,
        }];

        let scaled = calculator.scale_ingredients(&ingredients, 1.5);
        assert_eq!(scaled[0].quantity, 300.0);
    }

    #[test]
    fn test_volume_calculation_round() {
        let calculator = FormCalculator::new();
        let form = FormCalculator::create_round_form(9.0, 5.0);

        let volume = calculator.calculate_volume(&form);

        // Should match the pre-calculated volume
        assert!((volume - form.volume_ml).abs() < 1.0);
    }
}
