
%代价函数f1
function  [dd, a, b, d_theta, f1] = caculate_f1(P,A,d,ki,kjk,theta,mode)
    
    if mode == 3
        d_d1 = norm(P-A(1,:))-d(1);
        d_d2 = norm(P-A(2,:))-d(2);
        d_d3 = norm(P-A(3,:))-d(3);

        a12 = A(2,:)-A(1,:);
        b12 = P-(A(2,:)+A(1,:))/2;
        d_theta12 = pi/2 - acos(dot(a12,b12)/(norm(a12)*norm(b12))) - theta(1);

        a13 = A(3,:)-A(1,:);
        b13 = P-(A(3,:)+A(1,:))/2;
        d_theta13 = pi/2 - acos(dot(a13,b13)/(norm(a13)*norm(b13))) - theta(2);

        a23 = A(3,:)-A(2,:);
        b23 = P-(A(3,:)+A(2,:))/2;
        d_theta23 = pi/2 - acos(dot(a23,b23)/(norm(a23)*norm(b23))) - theta(3);

        f1 = sum(ki.*[d_d1 d_d2 d_d3].^2) + sum(kjk.*[d_theta12 d_theta13 d_theta23].^2);
    
        dd = [d_d1 d_d2 d_d3];
        a = [a12; a13; a23];
        b = [b12; b13; b23];
        d_theta = [d_theta12 d_theta13 d_theta23];
    else
        d_d1 = norm(P-A(1,:))-d(1);
        d_d2 = norm(P-A(2,:))-d(2);
        d_d3 = norm(P-A(3,:))-d(3);
        d_d4 = norm(P-A(1,:))-d(4);

        a12 = A(2,:)-A(1,:);
        b12 = P-(A(2,:)+A(1,:))/2;
        d_theta12 = pi/2 - acos(dot(a12,b12)/(norm(a12)*norm(b12))) - theta(1);

        a13 = A(3,:)-A(1,:);
        b13 = P-(A(3,:)+A(1,:))/2;
        d_theta13 = pi/2 - acos(dot(a13,b13)/(norm(a13)*norm(b13))) - theta(2);

        a14 = A(4,:)-A(1,:);
        b14 = P-(A(4,:)+A(1,:))/2;
        d_theta14 = pi/2 - acos(dot(a14,b14)/(norm(a14)*norm(b14))) - theta(3);

        a23 = A(3,:)-A(2,:);
        b23 = P-(A(3,:)+A(2,:))/2;
        d_theta23 = pi/2 - acos(dot(a23,b23)/(norm(a23)*norm(b23))) - theta(4);

        a24 = A(4,:)-A(2,:);
        b24 = P-(A(4,:)+A(2,:))/2;
        d_theta24 = pi/2 - acos(dot(a24,b24)/(norm(a24)*norm(b24))) - theta(5);

        a34 = A(4,:)-A(3,:);
        b34 = P-(A(4,:)+A(3,:))/2;
        d_theta34 = pi/2 - acos(dot(a34,b34)/(norm(a34)*norm(b34))) - theta(6);

        f1 = sum(ki.*[d_d1 d_d2 d_d3 d_d4].^2) + sum(kjk.*[d_theta12 d_theta13 d_theta14 d_theta23 d_theta24 d_theta34].^2);
    
        dd = [d_d1 d_d2 d_d3 d_d4];
        a = [a12; a13; a14; a23; a24; a34];
        b = [b12; b13; b14; b23; b24; b34];
        d_theta = [d_theta12 d_theta13 d_theta14 d_theta23 d_theta24 d_theta34];
    end
    
end
