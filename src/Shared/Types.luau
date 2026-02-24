--[=[
	@class Types
	
	Definições de tipos centralizadas para ITDV
]=]

export type ItemId = number
export type UserId = number
export type AvatarId = string

export type CatalogItem = {
	Id: ItemId,
	Name: string,
	AssetType: Enum.AvatarAssetType,
	ItemType: Enum.AvatarItemType,
	Price: number,
	Creator: string,
	CreatedAt: number,
	UpdatedAt: number,
	IsUGC: boolean,
	IsFeatured: boolean,
	Description: string?,
	Tags: { string }?,
}

export type AvatarData = {
	UserId: UserId,
	AvatarId: AvatarId,
	Name: string,
	Accessories: { ItemId },
	Clothing: { ItemId },
	BodyParts: { ItemId },
	Scales: {
		Head: number,
		Torso: number,
		LeftArm: number,
		RightArm: number,
		LeftLeg: number,
		RightLeg: number,
	},
	Colors: {
		Head: Color3,
		Torso: Color3,
		LeftArm: Color3,
		RightArm: Color3,
		LeftLeg: Color3,
		RightLeg: Color3,
	},
	CreatedAt: number,
	UpdatedAt: number,
	IsPublic: boolean,
}

export type UserProfile = {
	UserId: UserId,
	Username: string,
	Avatars: { AvatarId },
	SavedAvatars: { AvatarData },
	Preferences: {
		Theme: "dark" | "light",
		Language: string,
		NotificationsEnabled: boolean,
	},
	CreatedAt: number,
	UpdatedAt: number,
	LastSignIn: number,
}

export type SearchQuery = {
	SearchTerm: string?,
	AssetType: Enum.AvatarAssetType?,
	ItemType: Enum.AvatarItemType?,
	MinPrice: number?,
	MaxPrice: number?,
	SortBy: "name" | "price" | "newest" | "popular"?,
	SortOrder: "asc" | "desc"?,
	Limit: number?,
	Offset: number?,
}

export type SearchResult = {
	Items: { CatalogItem },
	Total: number,
	HasMore: boolean,
}

export type ThemeConfig = {
	Name: string,
	Colors: {
		Primary: Color3,
		Secondary: Color3,
		Accent: Color3,
		Background: Color3,
		Surface: Color3,
		Text: Color3,
		TextSecondary: Color3,
		Success: Color3,
		Warning: Color3,
		Error: Color3,
		Info: Color3,
	},
	Font: {
		Body: string,
		Heading: string,
		Monospace: string,
	},
	FontWeight: {
		Body: Enum.FontWeight,
		Bold: Enum.FontWeight,
		Heading: Enum.FontWeight,
	},
	TextSize: {
		Small: number,
		Base: number,
		Large: number,
		XLarge: number,
	},
	CornerRadius: {
		Small: UDim,
		Base: UDim,
		Large: UDim,
	},
	Spacing: {
		XSmall: number,
		Small: number,
		Base: number,
		Large: number,
		XLarge: number,
	},
}

export type Config = {
	Theme: ThemeConfig?,
	DataStoreEnabled: boolean?,
	AvatarSavingAllowed: boolean?,
	MaxAccessories: number?,
	MaxSavedAvatars: number?,
	EnableUGC: boolean?,
	EnableFeatured: boolean?,
	HiddenCoreGui: { string }?,
	EditModes: { "Marketplace" | "Inventory" | "Customize" }?,
	Debug: boolean?,
}

export type Signal<T> = {
	Connect: (self: Signal<T>, callback: (value: T) -> ()) -> { Disconnect: (self: any) -> () },
	Fire: (self: Signal<T>, value: T) -> (),
	Wait: (self: Signal<T>) -> T,
}

export type State<T> = {
	get: (self: State<T>) -> T,
	set: (self: State<T>, value: T) -> (),
	subscribe: (self: State<T>, callback: (value: T) -> ()) -> () -> (),
}

return {}
