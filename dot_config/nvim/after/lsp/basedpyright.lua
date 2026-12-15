-- The default mode "recommended" reports each unknown type. A project config has precedence.
return {
	settings = {
		basedpyright = {
			analysis = {
				typeCheckingMode = "standard",
			},
		},
	},
}
