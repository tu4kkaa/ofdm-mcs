function word = encode(info, code)
%ENCODE Систематический код. Синдром каждого слова должен быть нулевым.
info = double(info);
word = [info; mod(code.F*info, 2)];
assert(~any(mod(code.H*word,2), 'all'), 'Ненулевой синдром при передаче.');
end
