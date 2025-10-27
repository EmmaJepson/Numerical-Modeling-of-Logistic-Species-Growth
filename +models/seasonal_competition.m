function dPdt = seasonal_competition(t, P, r1, K1_0, A1, w1, alpha, r2, K2_0, A2, w2, beta)
    K1 = K1_0 + A1*sin(w1*t);
    K2 = K2_0 + A2*sin(w2*t);
    
    P1 = P(1);
    P2 = P(2);

    dP1dt = r1*P1*(1 - (P1 + alpha*P2)/K1);
    dP2dt = r2*P2*(1 - (P2 + beta*P1)/K2);

    dPdt = [dP1dt; dP2dt];
end