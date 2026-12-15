const otpLength = 6;

bool isValidOtp(String code) =>
    code.length == otpLength &&
    code.codeUnits.every((unit) => unit >= 48 && unit <= 57);