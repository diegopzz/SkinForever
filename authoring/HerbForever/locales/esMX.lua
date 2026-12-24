-- El español de México, en lo que se aparta del de España. Lo demás se toma de esES.
local ADDON, ns = ...

ns.Locales = ns.Locales or {}

local L = {}
ns.Locales.esMX = L

-- Las palabras son las mismas; la tabla se toma entera, porque una parcial caería al inglés.
L.profession = ns.Locales.esES.profession

-- Los rangos, como los nombra el juego en este idioma.
L.rank = {
	[2366] = "Aprendiz de herboristería",
	[2368] = "Oficial de herboristería",
	[3570] = "Experto en herboristería",
	[11993] = "Herboristería de artesano",
}
