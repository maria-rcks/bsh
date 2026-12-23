// bench N < cases ; a case is a folder with argv (NUL separated) and env (NUL separated). Runs all interleaved, output to a file.
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <spawn.h>
#include <sys/wait.h>
#include <sys/resource.h>
#include <fcntl.h>
#include <unistd.h>
#include <time.h>
static char**vec(const char*p){FILE*f=fopen(p,"r");if(!f){perror(p);exit(1);}char*b=malloc(1<<20);size_t n=fread(b,1,(1<<20)-1,f);b[n]=0;char**v=calloc(512,8);int k=0;for(size_t i=0;i<n;i+=strlen(b+i)+1)v[k++]=b+i;return v;}
static int cmp(const void*a,const void*b){double x=*(double*)a,y=*(double*)b;return x<y?-1:x>y;}
int main(int c,char**a){int n=atoi(a[1]),m=c-2;char p[600];char***V=calloc(m,8),***E=calloc(m,8);double**T=calloc(m,8),**U=calloc(m,8);int*st=calloc(m,4);
 for(int i=0;i<m;i++){snprintf(p,600,"%s/argv",a[i+2]);V[i]=vec(p);snprintf(p,600,"%s/env",a[i+2]);E[i]=vec(p);T[i]=calloc(n,8);U[i]=calloc(n,8);}
 char out[64];snprintf(out,64,"/tmp/bench-out.%d",getpid());
 for(int r=-3;r<n;r++)for(int j=0;j<m;j++){int i=(j+r+3)%m;posix_spawn_file_actions_t f;posix_spawn_file_actions_init(&f);posix_spawn_file_actions_addopen(&f,0,"/dev/null",O_RDONLY,0);posix_spawn_file_actions_addopen(&f,1,out,O_WRONLY|O_CREAT|O_TRUNC,0600);posix_spawn_file_actions_adddup2(&f,1,2);
  struct timespec s,e;struct rusage u;pid_t q;int w;clock_gettime(CLOCK_MONOTONIC,&s);if(posix_spawn(&q,V[i][0],&f,0,V[i],E[i])){perror(V[i][0]);exit(1);}wait4(q,&w,0,&u);clock_gettime(CLOCK_MONOTONIC,&e);
  if(r>=0){T[i][r]=(e.tv_sec-s.tv_sec)*1e3+(e.tv_nsec-s.tv_nsec)/1e6;U[i][r]=u.ru_utime.tv_sec*1e3+u.ru_utime.tv_usec/1e3+u.ru_stime.tv_sec*1e3+u.ru_stime.tv_usec/1e3;}st[i]=WEXITSTATUS(w);posix_spawn_file_actions_destroy(&f);}
 for(int i=0;i<m;i++){qsort(T[i],n,8,cmp);qsort(U[i],n,8,cmp);printf("%s\t%.3f\t%.3f\t%.3f\t%d\n",a[i+2],T[i][n/2],T[i][n*9/10],U[i][n/2],st[i]);}unlink(out);}
