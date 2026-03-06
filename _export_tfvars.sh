terraform -chdir=$PWD/$1 output > $PWD/out_k8s_tenant.txt
sed -i 's/ = /=/' $PWD/out_k8s_tenant.txt
sed -i 's/out_/export TF_VAR_/' $PWD/out_k8s_tenant.txt