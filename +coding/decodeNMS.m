function info = decodeNMS(llr, code, cfg)
%DECODENMS Послойный Normalized Min-Sum с остановкой каждого слова отдельно.
% Внутри слоя независимы Z проверок. Столбец llr содержит одно кодовое слово.
belief = llr;
nFrames = size(llr,2);
active = 1:nFrames;
messages = cell(size(code.layers));
for r = 1:numel(code.layers)
    messages{r} = zeros(numel(code.layers{r}), nFrames);
end

for pass = 1:cfg.maxIter
    for r = 1:numel(code.layers)
        idx = code.layers{r};
        % Убираем старый вклад слоя. Оси q: проверка, ребро, кадр.
        q = belief(idx(:),active) - messages{r}(:,active);
        q = reshape(q, size(idx,1), size(idx,2), []);
        signs = 1 - 2*(q < 0);
        magnitudes = abs(q);
        sorted = sort(magnitudes, 2);
        first = sorted(:,1,:);
        second = sorted(:,2,:);
        % Исключаем своё ребро из минимума и произведения знаков.
        otherMin = first + (second-first).*(magnitudes == first);
        updated = cfg.alpha .* prod(signs,2) .* signs .* otherMin;
        messages{r}(:,active) = reshape(updated, numel(idx), []);
        belief(idx(:),active) = reshape(q + updated, numel(idx), []);
    end
    syndrome = mod(code.H*double(belief(:,active) < 0), 2);
    active = active(any(syndrome,1));
    if isempty(active)
        break
    end
end
info = belief(1:code.K,:) < 0;
end
