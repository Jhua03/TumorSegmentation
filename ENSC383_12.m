%a. the ratio of factors;
num = 5 * conv(conv([1 15], [1 26]), [1 72]);  % Multiply factors in the numerator
den = conv(conv(conv([1 0], [1 55]), [1 5 30]), conv([1 56], [1 27 52])); % Multiply factors in the denominator

G = tf(num, den);

%b. the ratio of polynomials.
num2 = [5 565 11970 140400];  % Expanded numerator polynomial
den2 = [1 138 5335 114280 1085200 873600];  % Expanded denominator polynomial

G2 = tf(num, den);