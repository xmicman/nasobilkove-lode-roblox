--!strict
-- Testy textů pro děti. Spouští je tests/run.luau.
local Texts = require("../src/client/Texts")

return function(expect: (string, any, any) -> ())
	expect("6 řad po 5", Texts.sumLabel(6, 5, true), "6 řad po 5")
	expect("2 sloupce po 7", Texts.sumLabel(2, 7, false), "2 sloupce po 7")
	expect("1 řada po 7", Texts.sumLabel(1, 7, true), "1 řada po 7")
	expect("součet", Texts.sumTerms(6, 5), "5 + 5 + 5 + 5 + 5 + 5")
	expect("soused", Texts.neighbour(24, 4), "od souseda 24: 24 + 4")
	expect("soused odečíst", Texts.neighbour(32, -4), "od souseda 32: 32 − 4")
	expect("rozklady 24", Texts.factors(24, 10), "3 × 8 = 4 × 6")
	expect("rozklady 49", Texts.factors(49, 10), "7 × 7")
	expect("příklad", Texts.equation(6, 5), "6 × 5 = ?")
	expect("příklad s číslem", Texts.equation(6, 5, "3"), "6 × 5 = 3")
	expect(
		"zásah dvou políček",
		Texts.shot(true, 24, 10, 2, 0, true),
		"Super-bomba! Vystřelil jsi 24 = 3 × 8 = 4 × 6. 2 zásahy!"
	)
	expect("potopení", Texts.shot(true, 30, 10, 1, 1, false), "Vystřelil jsi 30 = 3 × 10 = 5 × 6. 1 zásah! Loď je potopená!")
	expect("voda od počítače", Texts.shot(false, 49, 10, 0, 0, false), "Počítač vystřelil 49 = 7 × 7. Jen voda.")
	expect("opakované číslo", Texts.error("repeated", 24), "24 už jsi zkusil, vyber jiné číslo.")
	expect("mimo tabulku řeší MathUtils", Texts.error("not_in_table", 13), nil)
	expect("neznámý kód", Texts.error("wrong_phase"), nil)
	expect("otázka při odchodu", Texts.LEAVE_CONFIRM, "Opravdu odejít? Partie skončí.")
	expect("odejít", Texts.LEAVE_YES, "Odejít")
	expect("zůstat", Texts.LEAVE_NO, "Zůstat")
	expect("přepnout na 3D stůl", Texts.VIEW_3D, "3D stůl")
	expect("přepnout na mřížku", Texts.VIEW_GRID, "Mřížka")
end
