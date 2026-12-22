/* BUGWORLD Linux installer — Bugs are free !!!
   Embeds initialize/delete v2.2-draft2 shell scripts, extracts to a private per-run
   mkdtemp directory (0700) and runs with bash. Free software. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/stat.h>
#include <unistd.h>
#include <errno.h>
#include <sys/wait.h>
#include <limits.h>
#include "scripts.h"
/* RUN4: unbuffered line read (stdio buffering can swallow input
   meant for the script prompts). */
/* final=1: accept CR alone as Enter (child may leave terminal raw,
   Enter sends only '\r'; PC1 RUN5 Windows equivalent). Initial menu
   read waits for '\n' so no LF is left for the script's first prompt. */
static int read_line_raw_final(char*buf,int size,int final){
 int n=0; char ch;
 while(n<size-1){
  ssize_t r=read(0,&ch,1);
  if(r<=0) break;
  if(ch=='\n'||(final&&ch=='\r')) break; if(ch=='\r') continue;
  buf[n++]=ch;
 }
 buf[n]='\0';
 return n;
}
static int write_file(const char*path,const unsigned char*data,unsigned int len){
 FILE*f=fopen(path,"wb"); if(!f){perror(path);return 1;}
 if(fwrite(data,1,len,f)!=len){perror("write");fclose(f);return 1;}
 fclose(f); chmod(path,0700); return 0;
}
int main(int argc,char**argv){
 printf("BUGWORLD Installer — Bugs are free !!!\nPre-foundation scenario-two.\n\n");
 const char*mode=NULL; char**extra=malloc(sizeof(char*)*(argc+4)); int n=0;
 for(int i=1;i<argc;i++){
  if(!strcmp(argv[i],"--install")) mode="install";
  else if(!strcmp(argv[i],"--delete")) mode="delete";
  else if(!strcmp(argv[i],"--help")||!strcmp(argv[i],"-h")){
   printf("Usage: BUGWORLD-Setup-Linux [--install|--delete] [script arguments...]\n  --install  run initialize_ipo_regime.v2.2-draft2.sh\n  --delete   run delete_ipo_regime.v2.2-draft2.sh\n  Extra arguments forwarded, e.g. --no-open\n"); return 0;
  } else extra[n++]=argv[i];
 }
 if(!mode){
  printf("  [1] Install BUGWORLD (initialize)\n  [2] Delete BUGWORLD project\n  [Q] Quit\nChoice: ");
  char line[64]; read_line_raw_final(line,sizeof line,0);
  if(line[0]=='2') mode="delete"; else if(line[0]=='1'||line[0]=='\0') mode="install";
  else {printf("Quit.\n");return 0;}
 }
 char dir[]="/tmp/bugworld-installer-XXXXXX";
 if(!mkdtemp(dir)){perror("mkdtemp");return 1;}
 chmod(dir,0700);
 char init[PATH_MAX],del[PATH_MAX];
 snprintf(init,sizeof init,"%s/initialize_ipo_regime.v2.2-draft2.sh",dir);
 snprintf(del,sizeof del,"%s/delete_ipo_regime.v2.2-draft2.sh",dir);
 if(write_file(init,initialize_sh,initialize_sh_len)) return 1;
 if(write_file(del,delete_sh,delete_sh_len)) return 1;
 printf("Extracted scripts to private per-run directory %s\n",dir);
 char**args=malloc(sizeof(char*)*(n+4)); int k=0;
 args[k++]="bash"; args[k++]=(char*)(!strcmp(mode,"delete")?del:init);
 for(int i=0;i<n;i++) args[k++]=extra[i];
 args[k]=NULL;
 pid_t pid=fork();
 if(pid==0){execvp("bash",args);perror("bash");_exit(1);}
 int status=0; waitpid(pid,&status,0);
 unlink(init); unlink(del); rmdir(dir);
 int code=WIFEXITED(status)?WEXITSTATUS(status):1;
 printf("\nBUGWORLD %s finished with exit code %d.\n",mode,code);
 if(n==0 && isatty(0)){
  /* Douglas ruling 2026-12-20: Enter closes the terminal, as it
     used to. Typing CLOSE then Enter also closes. */
  char line[64];
  printf("Press Enter to close...");
  fflush(stdout);
  read_line_raw_final(line,sizeof line,1);
 }
 return code;
}
