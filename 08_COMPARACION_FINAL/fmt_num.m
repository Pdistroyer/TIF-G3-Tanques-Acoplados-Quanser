function s = fmt_num(x, d, signo)
% FMT_NUM  Numero para LaTeX con coma decimal.  fmt_num(-0.071,2,true) -> '$-$0,07'
% Inf -> '$>$75' (ts que no entra en la banda), NaN -> '--'.
if nargin < 3, signo = false; end
if isnan(x), s = '--'; return; end
if isinf(x), s = '$>$75'; return; end
x = round(x*10^d)/10^d;
if x == 0, x = 0; end                       % evita -0
s = sprintf(['%.' num2str(d) 'f'], abs(x));
s = strrep(s, '.', ',');
if x < 0, s = ['$-$' s]; elseif signo && x > 0, s = ['+' s]; end
end
