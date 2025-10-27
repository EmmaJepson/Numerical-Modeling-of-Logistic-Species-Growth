function dPdt = competition(t, P, r1, K1, alpha, r2, K2, beta)
    P1 = P(1);
    P2 = P(2);

    dP1dt = r1*P1*(1-(P1+alpha*P2)/K1);
    dP2dt = r2*P2*(1-(P2+beta*P1)/K2);

    dPdt = [dP1dt; dP2dt];
end