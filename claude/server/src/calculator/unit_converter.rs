/// Stateless unit conversion utilities.
pub struct UnitConverter;

impl UnitConverter {
    /// Convert an amount from one unit to another using their base factors.
    /// Both units must have the same physical entity.
    pub fn convert(amount: f64, from_factor: f64, to_factor: f64) -> f64 {
        if to_factor == 0.0 {
            return amount;
        }
        amount * from_factor / to_factor
    }

    /// Check whether two physical entity strings are compatible for conversion.
    pub fn can_convert(from_entity: &str, to_entity: &str) -> bool {
        from_entity == to_entity
    }

    /// Round a quantity to a sensible precision based on physical entity and magnitude.
    pub fn smart_round(quantity: f64, physical_entity: &str) -> f64 {
        match physical_entity {
            "weight" => {
                if quantity > 10.0 {
                    quantity.round() // round to 1g
                } else {
                    (quantity * 10.0).round() / 10.0 // round to 0.1g
                }
            }
            "volume" => {
                if quantity > 50.0 {
                    quantity.round() // round to 1ml
                } else {
                    (quantity * 10.0).round() / 10.0 // round to 0.1ml
                }
            }
            "count" => {
                // Round to nearest 0.25
                (quantity * 4.0).round() / 4.0
            }
            _ => (quantity * 100.0).round() / 100.0,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_convert_kg_to_g() {
        // 2 kg -> g:  2 * 1000 / 1 = 2000
        let result = UnitConverter::convert(2.0, 1000.0, 1.0);
        assert!((result - 2000.0).abs() < 0.001);
    }

    #[test]
    fn test_convert_g_to_oz() {
        // 100g -> oz:  100 * 1.0 / 28.3495 ≈ 3.527
        let result = UnitConverter::convert(100.0, 1.0, 28.3495);
        assert!((result - 3.527).abs() < 0.01);
    }

    #[test]
    fn test_can_convert() {
        assert!(UnitConverter::can_convert("weight", "weight"));
        assert!(!UnitConverter::can_convert("weight", "volume"));
    }

    #[test]
    fn test_smart_round_weight() {
        assert_eq!(UnitConverter::smart_round(250.4, "weight"), 250.0);
        assert_eq!(UnitConverter::smart_round(2.34, "weight"), 2.3);
    }

    #[test]
    fn test_smart_round_count() {
        assert_eq!(UnitConverter::smart_round(2.3, "count"), 2.25);
        assert_eq!(UnitConverter::smart_round(2.6, "count"), 2.5);
    }
}
