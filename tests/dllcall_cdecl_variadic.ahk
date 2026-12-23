; Regression tests for DllCall calling convention handling.
; Run under each target architecture (x86, x64, ARM64); exits with code 0 if all tests pass.
#Requires AutoHotkey v2.0

tests := 0
failures := 0

Log(s) {
	FileAppend(s "`n", "*", "UTF-8")
}

RunTest(name, expected, fn) {
	global tests, failures
	tests += 1
	try
		actual := fn()
	catch as e {
		failures += 1
		Log("FAIL " name ": threw " e.Message)
		return
	}
	if (actual == expected)
		Log("PASS " name)
	else {
		failures += 1
		Log("FAIL " name ": expected [" expected "] got [" actual "]")
	}
}

RuntimeMachine() {
	static machine := 0
	if !machine {
		try {
			buf := FileRead(A_AhkPath, "RAW")
			if (StrGet(buf, 2, "CP0") == "MZ")
				machine := NumGet(buf, NumGet(buf, 0x3C, "uint") + 4, "ushort")
			buf := ""
		}
	}
	return machine
}

Sprintf1(format, argType, argValue, returnType) {
	buf := Buffer(256, 0)
	DllCall("msvcrt\sprintf", "Ptr", buf.Ptr, "AStr", format, argType, argValue, returnType)
	return StrGet(buf.Ptr, "CP0")
}

Sprintf12(returnType) {
	buf := Buffer(512, 0)
	DllCall("msvcrt\sprintf", "Ptr", buf.Ptr, "AStr", "%d,%d,%d,%d,%d,%d,%d,%d,%d,%f", "Int", 1, "Int", 2, "Int", 3, "Int", 4, "Int", 5, "Int", 6, "Int", 7, "Int", 8, "Int", 9, "Double", 2.5, returnType)
	return StrGet(buf.Ptr, "CP0")
}

FixedLdexp(returnType) {
	r := DllCall("msvcrt\ldexp", "Double", 1.5, "Int", 3, returnType)
	return (Abs(r - 12.0) < 1e-9) ? "ok" : "got " r
}

FixedAtan2f(returnType) {
	r := DllCall("msvcrt\atan2f", "Float", 1.0, "Float", 2.0, returnType)
	return (Abs(r - 0.4636476) < 1e-6) ? "ok" : "got " r
}

if (A_PtrSize = 8) {
	RunTest("fixed ldexp (no keyword)", "ok", () => FixedLdexp("Double"))
}
RunTest("fixed ldexp (CDecl)", "ok", () => FixedLdexp("CDecl Double"))
RunTest("fixed atan2f (CDecl Float)", "ok", () => FixedAtan2f("CDecl Float"))
RunTest("variadic GP-only (Variadic)", "7", () => Sprintf1("%d", "Int", 7, "Variadic Int"))
RunTest("variadic GP-only (bare Variadic)", "7", () => Sprintf1("%d", "Int", 7, "Variadic"))
RunTest("variadic Double (Variadic)", "1.500000", () => Sprintf1("%f", "Double", 1.5, "Variadic Int"))
RunTest("variadic GP-only (CDecl Variadic)", "7", () => Sprintf1("%d", "Int", 7, "CDecl Variadic Int"))
RunTest("variadic GP-only (Variadic CDecl)", "7", () => Sprintf1("%d", "Int", 7, "Variadic CDecl Int"))
RunTest("variadic 12 args (Variadic)", "1,2,3,4,5,6,7,8,9,2.500000", () => Sprintf12("Variadic Int"))
if (RuntimeMachine() = 0xAA64) {
	; A named fixed float parameter is passed raw in a GP slot; it is not promoted to double.
	RunTest("variadic Float raw bits (ARM64)", "3FC00000", () => Sprintf1("%08X", "Float", 1.5, "Variadic Int"))
}

Log(Format("{1} tests, {2} failures", tests, failures))
ExitApp(failures ? 1 : 0)
