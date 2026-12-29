module words;

import benchmark;
import helper;
import std::io;
import std::collections::map;

struct WordsData
{
	long words;
	long word_len;
	String text;
	usz text_size;
	uint checksum_val;
}

fn void words_data_init(WordsData* data)
{
	data.words = helper::helper_config_i64("Etc::Words", "words");
	data.word_len = helper::helper_config_i64("Etc::Words", "word_len");

	data.text = "";
	data.text_size = 0;
	data.checksum_val = 0;
}

fn void words_prepare(Benchmark* self)
{
	WordsData* data = (WordsData*)self.data;

	if (data.text.len > 0)
	{
		mem::free(data.text.ptr);
		data.text = "";
		data.text_size = 0;
	}

	String chars    = "abcdefghijklmnopqrstuvwxyz";
	uint char_count = (uint)chars.len;

	DString ds = dstring::new(mem);

	for (long i = 0; i < data.words; i++)
	{
		int length = (int)helper::helper_next_int((uint)data.word_len) + (int)helper::helper_next_int(3) + 3;

		for (int j = 0; j < length; j++)
		{
			uint idx = (uint)helper::helper_next_int(char_count);
			ds.append_char(chars.ptr[idx]);
		}
		if (i < data.words - 1)
		{
			ds.append_char(' ');
		}
	}

	data.text = ds.copy_str(mem);
	data.text_size = data.text.len;

	ds.free();
}

fn void words_run(Benchmark* self, int iteration_id)
{
	WordsData* data = (WordsData*)self.data;

	HashMap{String, int} frequencies;
	frequencies.init(mem);

	Splitter splitter = data.text.tokenize(" ");

	while (try word = splitter.next())
	{
		*frequencies.get_or_create_ref(word) += 1;
	}

	String max_word = "";
	int max_count   = 0;
	int freq_size   = 0;

	frequencies.@each_entry(; Entry{String, int}* e)
	{
		freq_size++;
		if (e.value > max_count)
		{
			max_count = e.value;
			max_word = e.key;
		}
	};

	uint word_checksum = helper::helper_checksum_string(max_word);
	data.checksum_val += (uint)max_count + word_checksum + (uint)freq_size;

	frequencies.free();
}

fn uint words_checksum(Benchmark* self)
{
	WordsData* data = (WordsData*)self.data;
	return data.checksum_val;
}

fn void words_cleanup(Benchmark* self)
{
	WordsData* data = (WordsData*)self.data;
	if (data.text.len > 0)
	{
		mem::free(data.text.ptr);
		data.text = "";
		data.text_size = 0;
	}
}

fn Benchmark* words_create() @cname("Words_create") @export
{
	Benchmark* bench = benchmark::benchmark_create("Etc::Words");

	WordsData* data = mem::new(WordsData);
	words_data_init(data);

	bench.data = data;
	bench.prepare = (PrepareFn)&words_prepare;
	bench.run = (RunFn)&words_run;
	bench.checksum = (ChecksumFn)&words_checksum;
	bench.cleanup = (CleanupFn)&words_cleanup;

	return bench;
}