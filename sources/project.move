 module MyModule::TokenizedRealEstate {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;

    /// Struct representing a tokenized real estate property
    struct RealEstateProperty has store, key {
        property_value: u64,    // Total value of the property in APT tokens
        tokens_sold: u64,       // Number of tokens sold to investors
        total_tokens: u64,      // Total tokens representing the property
        price_per_token: u64,   // Price per token in APT
    }

    /// Function to tokenize a real estate property
    /// Creates tokens representing fractional ownership of the property
    public fun tokenize_property(
        owner: &signer, 
        property_value: u64, 
        total_tokens: u64
    ) {
        let price_per_token = property_value / total_tokens;
        
        let property = RealEstateProperty {
            property_value,
            tokens_sold: 0,
            total_tokens,
            price_per_token,
        };
        
        move_to(owner, property);
    }

    /// Function for investors to buy tokens representing fractional ownership
    /// Transfers APT from investor to property owner and updates tokens sold
    public fun buy_property_tokens(
        investor: &signer, 
        property_owner: address, 
        num_tokens: u64
    ) acquires RealEstateProperty {
        let property = borrow_global_mut<RealEstateProperty>(property_owner);
        
        // Check if enough tokens are available
        assert!(property.tokens_sold + num_tokens <= property.total_tokens, 1);
        
        // Calculate total cost
        let total_cost = num_tokens * property.price_per_token;
        
        // Transfer payment from investor to property owner
        let payment = coin::withdraw<AptosCoin>(investor, total_cost);
        coin::deposit<AptosCoin>(property_owner, payment);
        
        // Update tokens sold
        property.tokens_sold = property.tokens_sold + num_tokens;
    }
}