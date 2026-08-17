

function  d_theta = dtheta(a,b)
    
    d_theta = [0,0,0];
    d_theta(1) = (a(1)*(b(2)^2+b(3)^2) - b(1)*(a(2)*b(2)+a(3)*b(3)) ) / (norm(a)*norm(b)^3* sqrt(1-(a*b'/norm(a)/norm(b))^2) );
    d_theta(2) = (a(2)*(b(1)^2+b(3)^2) - b(2)*(a(1)*b(1)+a(3)*b(3)) ) / (norm(a)*norm(b)^3* sqrt(1-(a*b'/norm(a)/norm(b))^2) );
    d_theta(3) = (a(3)*(b(1)^2+b(2)^2) - b(3)*(a(2)*b(2)+a(1)*b(1)) ) / (norm(a)*norm(b)^3* sqrt(1-(a*b'/norm(a)/norm(b))^2) );
    
end
