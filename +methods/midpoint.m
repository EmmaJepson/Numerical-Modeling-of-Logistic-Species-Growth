function [t, P] = midpoint(odefun, T, h, P0, varargin)
    t = 0:h:T;
    P = zeros(length(P0), length(t));
    P(:,1) = P0;
    for n = 1:length(t)-1
        k1 = h*odefun(t(n), P(:,n), varargin{:});
        k2 = h*odefun(t(n)+h/2, P(:,n) + k1/2, varargin{:});
        P(:,n+1) = P(:,n) + k2;
    end
end