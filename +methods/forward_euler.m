function [t, P] = forward_euler(odefun, T, h, P0, varargin)
    t = 0:h:T;
    P = zeros(length(P0), length(t));
    P(:,1) = P0;
    for n = 1:length(t)-1
        dPdt = odefun(t(n), P(:,n), varargin{:});
        P(:,n+1) = P(:,n) + h*dPdt;
    end
end