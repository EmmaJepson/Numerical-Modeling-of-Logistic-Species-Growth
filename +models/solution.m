function P = solution(t, P_0, r, K)
    P =(K*P_0*exp(r*t))./(K+P_0*(exp(r*t)-1));
end