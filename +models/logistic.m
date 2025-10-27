function dPdt = logistic(t, P, r, K)
    dPdt = r*P*(1-P/K);
end