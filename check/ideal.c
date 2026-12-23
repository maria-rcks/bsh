// The least a perfect shell could do: parse nothing, start only what can't be taken in, filter the rest in this process.
// ideal [-c] [-g] [-p DIR] STAGES...  stages: "x:prog arg arg" external, "|" pipes to the next, ";" next command; internal: h:N head, t:N tail, r:A,B lines, n nl, f:FILE cat, g:WORD grep, e:TEXT echo
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <spawn.h>
#include <sys/wait.h>
#include <sys/mman.h>
#include <sys/stat.h>
extern char**environ;static char*buf;static size_t len,cap;
static void slurp(int fd,long lines){long seen=0;for(;;){if(cap-len<65536){cap=cap?cap*2:262144;buf=realloc(buf,cap);}ssize_t k=read(fd,buf+len,65536);if(k<=0)break;if(lines>0)for(ssize_t i=0;i<k;i++)if(buf[len+i]=='\n'&&++seen>=lines){len+=i+1;return;}len+=k;}}
static void out(char*b,size_t n){while(n){ssize_t k=write(1,b,n);if(k<=0)break;b+=k;n-=k;}}
static pid_t run(char*s,int in,int o){char*v[64];int k=0;for(char*t=strtok(s," ");t;t=strtok(0," "))v[k++]=t;v[k]=0;posix_spawn_file_actions_t f;posix_spawn_file_actions_init(&f);if(in>=0)posix_spawn_file_actions_adddup2(&f,in,0);if(o>=0)posix_spawn_file_actions_adddup2(&f,o,1);pid_t p=0;posix_spawnp(&p,v[0],&f,0,v,environ);return p;}
static void lines(long a,long b){long l=1;char*p=buf,*e=buf+len,*s=0;while(p<e){if(l==a)s=p;char*q=memchr(p,'\n',e-p);p=q?q+1:e;if(l==b)break;l++;}if(!s){len=0;return;}len=p-s;memmove(buf,s,len);}
int main(int c,char**a){int i=1;
 for(;i<c&&a[i][0]=='-';i++){if(a[i][1]=='c'){int f=open("/home/user/h/.claude/snapshot.sh",O_RDONLY);struct stat s;if(f>=0){fstat(f,&s);char*m=mmap(0,65536,PROT_READ,MAP_PRIVATE,f,0);volatile char x=0;for(int k=0;k<s.st_size;k+=4096)x+=m[k];close(f);}}
  if(a[i][1]=='g'){char g[]="/home/user/h/.claude/rm-guard/x/rm -f";int s;pid_t p=run(g,-1,-1);waitpid(p,&s,0);}
  if(a[i][1]=='p'){if(chdir(a[++i]))return 1;}}
 int have=0;
 for(;i<c;i++){char*s=a[i];if(!strcmp(s,";")){if(have)out(buf,len);len=0;have=0;continue;}if(!strcmp(s,"|"))continue;
  int more=i+2<c&&!strcmp(a[i+1],"|");
  if(s[0]=='x'){int f[2];pid_t p;if(!more){p=run(s+2,-1,-1);int w;waitpid(p,&w,0);continue;}pipe2(f,O_CLOEXEC);p=run(s+2,-1,f[1]);close(f[1]);long lim=a[i+2][0]=='h'?atol(a[i+2]+2):0;len=0;slurp(f[0],lim);close(f[0]);int w;waitpid(p,&w,0);have=1;}
  else{have=1;if(s[0]=='f'){int f=open(s+2,O_RDONLY);len=0;slurp(f,0);close(f);}
   if(s[0]=='h')lines(1,atol(s+2));if(s[0]=='r'){char*q=strchr(s,',');lines(atol(s+2),atol(q+1));}
   if(s[0]=='t'){long n=atol(s+2);char*p=buf+len;if(len)p--;while(p>buf&&n){p--;if(*p=='\n')n--;}if(p>buf)p++;len=buf+len-p;memmove(buf,p,len);}
   if(s[0]=='e'){len=0;if(!cap)buf=malloc(cap=262144);len=sprintf(buf,"%s\n",s+2);}
   if(s[0]=='n'||s[0]=='g'||s[0]=='G'){char*o=malloc(len*4+64),*w=o,*p=buf,*e=buf+len;long l=0;while(p<e){char*q=memchr(p,'\n',e-p);q=q?q+1:e;if(s[0]=='n'){w+=sprintf(w,"%6ld\t",++l);w=mempcpy(w,p,q-p);}else{l++;if(memmem(p,q-p,s+2,strlen(s+2))){if(s[0]=='G')w+=sprintf(w,"%ld:",l);w=mempcpy(w,p,q-p);}}p=q;}buf=o;len=w-o;cap=len*4+64;}}
 }
 if(have)out(buf,len);if(a[1]&&!strcmp(a[1],"-c")){int f=open("/tmp/ideal-cwd",O_WRONLY|O_CREAT|O_TRUNC,0600);char d[4096];if(getcwd(d,4096))write(f,d,strlen(d));close(f);}
 _exit(0);}
