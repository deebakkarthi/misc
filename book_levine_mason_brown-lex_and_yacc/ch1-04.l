%{
enum state_enum {
	LOOKUP = 0,
	VERB,
	ADV,
	ADJ,
	NOUN,
	PREP,
	PRON,
	CONJ,
};

enum state_enum state;

int word_add(enum state_enum state, char *word);
enum state_enum word_lookup(char *word);
%}


%%
\n	{state = LOOKUP;}

^verb 	{state = VERB;}
^adj { state = ADJ; }
^adv { state = ADV; }
^noun { state = NOUN; }
^prep { state = PREP; }
^pron { state = PRON; }
^conj { state = CONJ; }

[a-zA-Z]+	{
	if(state != LOOKUP) {
	word_add(state, yytext);
	}else{
		switch(word_lookup(yytext)) {
			case VERB: printf("%s: verb\n", yytext); break;
			case ADJ: printf("%s: adjective\n", yytext); break;
			case ADV: printf("%s: adverb\n", yytext); break;
			case NOUN: printf("%s: noun\n", yytext); break;
			case PREP: printf("%s: preposition\n", yytext); break;
			case PRON: printf("%s: pronoun\n", yytext); break;
			case CONJ: printf("%s: conjunction\n", yytext); break;
			default:  printf("%s: don't recognize\n", yytext); break; 
		}
	}
}
.	;
%%

#define da_append(array, item) do{\
	if(array.capacity == 0){\
		array.items = malloc(MINSIZE*sizeof(array.items[0]));\
		array.capacity = MINSIZE;\
	}\
	if(array.count >= array.capacity){\
		array.capacity *=  2;\
		array.items = realloc(array.items, array.capacity*sizeof(array.items[0]));\
	}\
	array.items[array.count++] = item;\
}while(0);

#define MINSIZE 8
struct word_struct {
	char * word;
	enum state_enum word_type;
};

struct word_da {
	struct word_struct *items;
	size_t capacity;
	size_t count;
};

struct word_da words = {0};
enum state_enum word_lookup(char *word)
{
	for(size_t i = 0; i < words.count; i++){
		if(strcmp(words.items[i].word, word) == 0){
			return words.items[i].word_type;
		}
	}
	return LOOKUP;
}

int word_add(enum state_enum state, char *word)
{
	if(word_lookup(word) != LOOKUP){
		return 0;
	}

	struct word_struct tmp;
	tmp.word = malloc(strlen(word)+1);
	strcpy(tmp.word, word);
	tmp.word_type = state;
	da_append(words, tmp);
	return 1;
}


int main() {
	yylex();
	return 0;
}
